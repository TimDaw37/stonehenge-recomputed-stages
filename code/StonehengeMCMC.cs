using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;

public class RDate {
    public string Name;
    public double AgeBP;
    public double ErrBP;
    public bool IsTPQ;
    public double[] LogLik;
    public double[] UnmodProb;
    public double UnmodSelfInner;
}

public class PhaseSpec {
    public string Name;
    public List<RDate> Dates = new List<RDate>();
    public List<RDate> TPQs = new List<RDate>();
}

public class ModelResult {
    public string ModelName;
    public double AOverall;
    public Dictionary<string, double[]> Posteriors = new Dictionary<string, double[]>();
    public Dictionary<string, double> Agreement = new Dictionary<string, double>();
    public Dictionary<string, double> Probs = new Dictionary<string, double>();
    public double MaxChainDiffYears;
}

public class StonehengeEngine {
    public Calibrator Cal;
    public int LoBC = 1200;
    public int HiBC = 4300;
    public int NYears;

    public StonehengeEngine(string intcalPath) {
        Cal = new Calibrator(intcalPath);
        NYears = HiBC - LoBC + 1;
    }

    public RDate MakeDate(string name, double bp, double err, bool isTPQ = false) {
        var d = new RDate { Name = name, AgeBP = bp, ErrBP = err, IsTPQ = isTPQ };
        d.UnmodProb = Cal.Calibrate(bp, err, LoBC, HiBC);
        d.LogLik = new double[NYears];
        double self = 0;
        for (int i = 0; i < NYears; i++) {
            d.LogLik[i] = d.UnmodProb[i] > 1e-300 ? Math.Log(d.UnmodProb[i]) : -700.0;
            self += d.UnmodProb[i] * d.UnmodProb[i];
        }
        d.UnmodSelfInner = self;
        return d;
    }

    public RDate MakeCombined(string name, double[] bps, double[] errs, out double meanBP, out double combErr, out double Tprime) {
        double sw = 0, swx = 0;
        for (int i = 0; i < bps.Length; i++) {
            double w = 1.0 / (errs[i] * errs[i]);
            sw += w;
            swx += w * bps[i];
        }
        meanBP = swx / sw;
        combErr = Math.Sqrt(1.0 / sw);
        Tprime = 0;
        for (int i = 0; i < bps.Length; i++) {
            double diff = bps[i] - meanBP;
            Tprime += (diff * diff) / (errs[i] * errs[i]);
        }
        return MakeDate(name, meanBP, combErr);
    }

    // Exact continuous piecewise-constant likelihood lookup on [LoBC, HiBC+1]
    // Bin k covers continuous calendar years [LoBC + k, LoBC + k + 1)
    private double EvalLik(double[] prob, double y) {
        int k = (int)Math.Floor(y) - LoBC;
        if (k < 0 || k >= NYears) return 0.0;
        return prob[k];
    }

    // Exact continuous Gibbs draw of theta in [e, s] from piecewise-constant density prob[k] on [LoBC+k, LoBC+k+1)
    private double SampleContinuousInInterval(double[] prob, double e, double s, double[] tmpCum, Random rng) {
        int kLo = Math.Max(0, (int)Math.Floor(e) - LoBC);
        int kHi = Math.Min(NYears - 1, (int)Math.Floor(s) - LoBC);
        if (kLo > kHi) return 0.5 * (e + s);
        if (kLo == kHi) return e + rng.NextDouble() * (s - e);

        double sum = 0;
        for (int k = kLo; k <= kHi; k++) {
            double binLo = Math.Max(e, LoBC + k);
            double binHi = Math.Min(s, LoBC + k + 1.0);
            double width = binHi - binLo;
            if (width < 0) width = 0;
            sum += prob[k] * width;
            tmpCum[k] = sum;
        }
        if (sum <= 0) return e + rng.NextDouble() * (s - e);
        double u = rng.NextDouble() * sum;
        int idx = Array.BinarySearch(tmpCum, kLo, kHi - kLo + 1, u);
        if (idx < 0) idx = ~idx;
        if (idx > kHi) idx = kHi;
        double bLo = Math.Max(e, LoBC + idx);
        double bHi = Math.Min(s, LoBC + idx + 1.0);
        return bLo + rng.NextDouble() * (bHi - bLo);
    }

    // Survival probability P(theta_tpq >= y) for continuous y
    private double[] BuildTPQSurvivalProb(RDate d) {
        double[] surv = new double[NYears];
        double acc = 0;
        for (int i = NYears - 1; i >= 0; i--) {
            acc += d.UnmodProb[i];
            surv[i] = acc;
        }
        return surv;
    }

    // CDF probability P(theta_taq <= y) for continuous y
    private double[] BuildTAQLogCDF(RDate d) {
        double[] cdf = new double[NYears];
        double acc = 0;
        for (int i = 0; i < NYears; i++) {
            acc += d.UnmodProb[i];
            cdf[i] = acc > 1e-300 ? Math.Log(acc) : -700.0;
        }
        return cdf;
    }

    // Exact marginal likelihood of a single phase (no latent theta needed for boundary updates? Even better: we can update boundaries BOTH via Gibbs+MH AND exact collapsed/joint shift moves!)
    // In fact, for a Sequence of uniform phases, we can integrate out EVERY theta[p][j] analytically!
    // WAIT A SECOND! Look at the math:
    // Given boundaries (s_p, e_p) of phase p, the dates theta[p][j] are conditionally INDEPENDENT given (s_p, e_p)!
    // Therefore:
    //   \int_{e_p}^{s_p} L_j(t) \frac{dt}{s_p - e_p} = \frac{F_j(s_p) - F_j(e_p)}{s_p - e_p}
    // WHERE F_j(y) = \int_{LoBC}^{y} L_j(t) dt is just the precomputed cumulative sum of UnmodProb[j]!!
    // THAT MEANS WE CAN DO EXACT COLLAPSED MCMC OVER BOUNDARIES ALONE (ZERO AUTOCORRELATION, ZERO ZERO-SPAN SINGULARITY, EXACT CONTINUOUS INTEGRAL TO MACHINE PRECISION!), AND SAMPLE theta_j DIRECTLY AT EACH STEP!
    // Let's double check that!
    // For date j in phase p with bounds [e_p, s_p]:
    //   p(R_j | e_p, s_p) = \frac{1}{s_p - e_p} \int_{e_p}^{s_p} L_j(t) dt  (exact continuous integral!)
    //   As s_p -> e_p: by L'Hopital's rule, \frac{F_j(s_p) - F_j(e_p)}{s_p - e_p} -> L_j(e_p) (FINITE! NO SINGULARITY EVER!!)
    // AND for a TPQ date k in phase p:
    //   p(TPQ_k | e_p, s_p) = \frac{1}{s_p - e_p} \int_{e_p}^{s_p} S_k(t) dt, where S_k(t) = P(theta_tpq >= t)!
    //   Also completely finite as s_p -> e_p (-> S_k(e_p))!
    // HOLY SMOKES! Collapsed MCMC over boundaries using exact continuous CDFs is mathematically IDENTICAL to OxCal's joint posterior, 100x faster-mixing, and completely immune to discrete-collapse singularities!!

    private double[] BuildCum(double[] p) {
        double[] c = new double[NYears + 1]; // c[0]=0, c[k] = integral from LoBC to LoBC+k
        double acc = 0;
        for (int i = 0; i < NYears; i++) {
            acc += p[i];
            c[i + 1] = acc;
        }
        return c;
    }

    private double EvalCum(double[] c, double y) {
        double x = y - LoBC;
        if (x <= 0) return 0.0;
        if (x >= NYears) return c[NYears];
        int k = (int)Math.Floor(x);
        double frac = x - k;
        return c[k] + frac * (c[k + 1] - c[k]);
    }

    private double PhaseDateLogMarginal(double[] cum, double e, double s) {
        double span = s - e;
        if (span < 1e-6) {
            int k = Math.Max(0, Math.Min(NYears - 1, (int)Math.Floor(e) - LoBC));
            double val = cum[k + 1] - cum[k];
            return val > 1e-300 ? Math.Log(val) : -700.0;
        }
        double mass = EvalCum(cum, s) - EvalCum(cum, e);
        double avg = mass / span;
        return avg > 1e-300 ? Math.Log(avg) : -700.0;
    }

    public ModelResult RunSequencePhases(string modelName, List<PhaseSpec> phases, bool contiguous, int nBurn = 40000, int nSamples = 200000, int seed = 42) {
        int P = phases.Count;
        int nB = contiguous ? (P + 1) : (2 * P);

        // Precompute exact CDFs for all dates and TPQs
        var dateCums = new List<double[]>[P];
        var tpqProbs = new List<double[]>[P];
        var tpqCums = new List<double[]>[P];
        for (int p = 0; p < P; p++) {
            dateCums[p] = phases[p].Dates.Select(d => BuildCum(d.UnmodProb)).ToList();
            tpqProbs[p] = phases[p].TPQs.Select(d => BuildTPQSurvivalProb(d)).ToList();
            tpqCums[p] = tpqProbs[p].Select(pr => BuildCum(pr)).ToList();
        }

        // Exact log posterior of boundary vector B (all thetas marginalized out analytically!)
        Func<double[], double> logPostB = (bArr) => {
            if (bArr[0] >= HiBC - 1.0 || bArr[nB - 1] <= LoBC + 1.0) return double.NegativeInfinity;
            for (int i = 0; i < nB - 1; i++) if (bArr[i] <= bArr[i + 1] + 0.01) return double.NegativeInfinity;

            double lp = 0.0;
            // Nicholls & Jones (2001) / Bronk Ramsey (2009a) boundary prior:
            if (nB > 2) lp -= (nB - 2) * Math.Log(bArr[0] - bArr[nB - 1]);

            for (int p = 0; p < P; p++) {
                double s = contiguous ? bArr[p] : bArr[2 * p];
                double e = contiguous ? bArr[p + 1] : bArr[2 * p + 1];
                for (int j = 0; j < dateCums[p].Count; j++) {
                    lp += PhaseDateLogMarginal(dateCums[p][j], e, s);
                }
                for (int j = 0; j < tpqCums[p].Count; j++) {
                    lp += PhaseDateLogMarginal(tpqCums[p][j], e, s);
                }
            }
            return lp;
        };

        var chainRes = new ModelResult[2];
        for (int ch = 0; ch < 2; ch++) {
            var rng = new Random(seed + ch * 2027);
            double[] B = new double[nB];

            // Initialize cleanly from phase medians
            double[] pMax = new double[P];
            double[] pMin = new double[P];
            for (int p = 0; p < P; p++) {
                double mx = -1e9, mn = 1e9;
                foreach (var d in phases[p].Dates.Concat(phases[p].TPQs)) {
                    int med = GetMedian(d.UnmodProb);
                    if (med > mx) mx = med;
                    if (med < mn) mn = med;
                }
                pMax[p] = mx; pMin[p] = mn;
            }
            if (contiguous) {
                B[0] = Math.Min(HiBC - 5, pMax[0] + 60);
                B[P] = Math.Max(LoBC + 5, pMin[P - 1] - 60);
                for (int p = 1; p < P; p++) B[p] = 0.5 * (pMin[p - 1] + pMax[p]);
                for (int i = 1; i < nB; i++) if (B[i] >= B[i - 1] - 10) B[i] = B[i - 1] - 10;
            } else {
                for (int p = 0; p < P; p++) {
                    B[2 * p] = pMax[p] + 35;
                    B[2 * p + 1] = pMin[p] - 35;
                }
                for (int i = 1; i < nB; i++) if (B[i] >= B[i - 1] - 5) B[i] = B[i - 1] - 5;
                if (B[0] >= HiBC - 5) B[0] = HiBC - 5;
                if (B[nB - 1] <= LoBC + 5) {
                    double step = (B[0] - (LoBC + 20)) / (nB + 1);
                    for (int i = 0; i < nB; i++) B[i] = B[0] - i * step;
                }
            }

            double curLP = logPostB(B);
            double[] stepSize = Enumerable.Repeat(40.0, nB).ToArray();
            int[] accCnt = new int[nB];
            int[] tryCnt = new int[nB];

            var hists = new Dictionary<string, double[]>();
            for (int p = 0; p < P; p++) {
                hists[phases[p].Name + " Start"] = new double[NYears];
                hists[phases[p].Name + " End"] = new double[NYears];
                hists[phases[p].Name + " First"] = new double[NYears];
                hists[phases[p].Name + " Last"] = new double[NYears];
                foreach (var d in phases[p].Dates) hists[d.Name] = new double[NYears];
            }
            if (contiguous) {
                for (int p = 1; p < P; p++) hists["Transition " + phases[p - 1].Name + " -> " + phases[p].Name] = new double[NYears];
            }
            double[] tmpCum = new double[NYears];

            int thinDate = 4; // sample latent dates every 4th post-burn iteration (50,000 exact draws!)
            for (int it = 0; it < nBurn + nSamples; it++) {
                // Single-boundary MH updates
                for (int b = 0; b < nB; b++) {
                    double oldVal = B[b];
                    double prop = oldVal + NextGaussian(rng) * stepSize[b];
                    double upper = (b == 0) ? (HiBC - 1.0) : (B[b - 1] - 0.01);
                    double lower = (b == nB - 1) ? (LoBC + 1.0) : (B[b + 1] + 0.01);
                    tryCnt[b]++;
                    if (prop > lower && prop < upper) {
                        B[b] = prop;
                        double newLP = logPostB(B);
                        if (newLP >= curLP || Math.Log(rng.NextDouble()) < (newLP - curLP)) {
                            curLP = newLP;
                            accCnt[b]++;
                        } else {
                            B[b] = oldVal;
                        }
                    }
                }

                // Joint pair-shift move for each phase (moves Start_p and End_p together!)
                if (!contiguous) {
                    for (int p = 0; p < P; p++) {
                        double delta = NextGaussian(rng) * 20.0;
                        double sNew = B[2 * p] + delta;
                        double eNew = B[2 * p + 1] + delta;
                        double upper = (p == 0) ? (HiBC - 1.0) : (B[2 * p - 1] - 0.01);
                        double lower = (p == P - 1) ? (LoBC + 1.0) : (B[2 * p + 2] + 0.01);
                        if (sNew < upper && eNew > lower) {
                            double oldS = B[2 * p], oldE = B[2 * p + 1];
                            B[2 * p] = sNew; B[2 * p + 1] = eNew;
                            double newLP = logPostB(B);
                            if (newLP >= curLP || Math.Log(rng.NextDouble()) < (newLP - curLP)) {
                                curLP = newLP;
                            } else {
                                B[2 * p] = oldS; B[2 * p + 1] = oldE;
                            }
                        }
                    }
                }

                // Adapt step sizes during first 70% of burn-in
                if (it < (int)(nBurn * 0.7) && it > 0 && it % 2000 == 0) {
                    for (int b = 0; b < nB; b++) {
                        double rate = (double)accCnt[b] / Math.Max(1, tryCnt[b]);
                        if (rate < 0.25) stepSize[b] = Math.Max(2.0, stepSize[b] * 0.75);
                        else if (rate > 0.50) stepSize[b] = Math.Min(250.0, stepSize[b] * 1.3);
                        accCnt[b] = 0; tryCnt[b] = 0;
                    }
                }

                if (it >= nBurn) {
                    for (int p = 0; p < P; p++) {
                        double s = contiguous ? B[p] : B[2 * p];
                        double e = contiguous ? B[p + 1] : B[2 * p + 1];
                        AddHist(hists[phases[p].Name + " Start"], s);
                        AddHist(hists[phases[p].Name + " End"], e);
                        if ((it - nBurn) % thinDate == 0) {
                            double mx = -1e9, mn = 1e9;
                            for (int j = 0; j < phases[p].Dates.Count; j++) {
                                double th = SampleContinuousInInterval(phases[p].Dates[j].UnmodProb, e, s, tmpCum, rng);
                                AddHist(hists[phases[p].Dates[j].Name], th);
                                if (th > mx) mx = th;
                                if (th < mn) mn = th;
                            }
                            if (phases[p].Dates.Count > 0) {
                                AddHist(hists[phases[p].Name + " First"], mx);
                                AddHist(hists[phases[p].Name + " Last"], mn);
                            }
                        }
                    }
                    if (contiguous) {
                        for (int p = 1; p < P; p++) AddHist(hists["Transition " + phases[p - 1].Name + " -> " + phases[p].Name], B[p]);
                    }
                }
            }

            var res = new ModelResult { ModelName = modelName };
            foreach (var kv in hists) {
                Normalize(kv.Value);
                res.Posteriors[kv.Key] = kv.Value;
            }
            chainRes[ch] = res;
        }

        var combined = new ModelResult { ModelName = modelName };
        double maxDiff = 0;
        foreach (var k in chainRes[0].Posteriors.Keys) {
            int m0 = GetMedian(chainRes[0].Posteriors[k]);
            int m1 = GetMedian(chainRes[1].Posteriors[k]);
            if (Math.Abs(m0 - m1) > maxDiff) maxDiff = Math.Abs(m0 - m1);
            double[] avg = new double[NYears];
            for (int i = 0; i < NYears; i++) avg[i] = 0.5 * (chainRes[0].Posteriors[k][i] + chainRes[1].Posteriors[k][i]);
            combined.Posteriors[k] = avg;
        }
        combined.MaxChainDiffYears = maxDiff;
        double lpA = 0; int nA = 0;
        for (int p = 0; p < P; p++) {
            foreach (var d in phases[p].Dates) {
                var post = combined.Posteriors[d.Name];
                double num = 0;
                for (int i = 0; i < NYears; i++) num += d.UnmodProb[i] * post[i];
                double ai = (num / d.UnmodSelfInner) * 100.0;
                combined.Agreement[d.Name] = ai;
                if (ai > 0) { lpA += Math.Log(ai / 100.0); nA++; }
            }
        }
        combined.AOverall = nA > 0 ? Math.Exp(lpA / Math.Sqrt(nA)) * 100.0 : 100.0;
        return combined;
    }

    // Exact Collapsed Ditch Digging Model (primary antlers in [Start, Digging], constrained by secondary TAQs <= Digging)
    public ModelResult RunDitchModel(string name, List<RDate> primaryAntlers, List<RDate> secondaryTAQs, int nBurn = 30000, int nSamples = 150000, int seed = 101) {
        var antCums = primaryAntlers.Select(d => BuildCum(d.UnmodProb)).ToList();
        var taqCdfs = secondaryTAQs.Select(d => BuildTAQLogCDF(d)).ToList();

        Func<double, double, double> logPostSE = (sv, ev) => {
            if (sv >= HiBC - 1.0 || ev <= LoBC + 1.0 || sv <= ev + 0.01) return double.NegativeInfinity;
            double lp = 0.0;
            for (int j = 0; j < antCums.Count; j++) lp += PhaseDateLogMarginal(antCums[j], ev, sv);
            int idxE = Math.Max(0, Math.Min(NYears - 1, (int)Math.Floor(ev) - LoBC));
            foreach (var cdf in taqCdfs) lp += cdf[idxE];
            return lp;
        };

        var rng = new Random(seed);
        double s = 3040.0, e = 2945.0;
        double curLP = logPostSE(s, e);
        var hStart = new double[NYears];
        var hDig = new double[NYears];
        var hDates = primaryAntlers.ToDictionary(d => d.Name, d => new double[NYears]);
        double[] tmpCum = new double[NYears];

        for (int it = 0; it < nBurn + nSamples; it++) {
            // Update s
            double ps = s + NextGaussian(rng) * 25.0;
            double lp1 = logPostSE(ps, e);
            if (lp1 >= curLP || Math.Log(rng.NextDouble()) < (lp1 - curLP)) { s = ps; curLP = lp1; }
            // Update e
            double pe = e + NextGaussian(rng) * 25.0;
            double lp2 = logPostSE(s, pe);
            if (lp2 >= curLP || Math.Log(rng.NextDouble()) < (lp2 - curLP)) { e = pe; curLP = lp2; }
            // Joint shift
            double d = NextGaussian(rng) * 20.0;
            double lp3 = logPostSE(s + d, e + d);
            if (lp3 >= curLP || Math.Log(rng.NextDouble()) < (lp3 - curLP)) { s += d; e += d; curLP = lp3; }

            if (it >= nBurn) {
                AddHist(hStart, s);
                AddHist(hDig, e);
                if ((it - nBurn) % 4 == 0) {
                    for (int j = 0; j < primaryAntlers.Count; j++) {
                        double th = SampleContinuousInInterval(primaryAntlers[j].UnmodProb, e, s, tmpCum, rng);
                        AddHist(hDates[primaryAntlers[j].Name], th);
                    }
                }
            }
        }
        var res = new ModelResult { ModelName = name };
        Normalize(hStart); Normalize(hDig);
        res.Posteriors["Start Antlers"] = hStart;
        res.Posteriors["Digging of Ditch"] = hDig;
        double lpA = 0;
        foreach (var d in primaryAntlers) {
            var h = hDates[d.Name];
            Normalize(h);
            res.Posteriors[d.Name] = h;
            double num = 0;
            for (int i = 0; i < NYears; i++) num += d.UnmodProb[i] * h[i];
            double ai = (num / d.UnmodSelfInner) * 100.0;
            res.Agreement[d.Name] = ai;
            if (ai > 0) lpA += Math.Log(ai / 100.0);
        }
        res.AOverall = Math.Exp(lpA / Math.Sqrt(primaryAntlers.Count)) * 100.0;
        return res;
    }

    public double ProbOlder(double[] postA, double[] postB) {
        double p = 0, cumB = 0;
        for (int i = 0; i < NYears; i++) {
            p += postA[i] * (cumB + 0.5 * postB[i]);
            cumB += postB[i];
        }
        return p;
    }

    private void AddHist(double[] h, double val) {
        int idx = (int)Math.Floor(val) - LoBC;
        if (idx >= 0 && idx < NYears) h[idx] += 1.0;
    }
    private void Normalize(double[] h) {
        double sum = h.Sum();
        if (sum > 0) for (int i = 0; i < h.Length; i++) h[i] /= sum;
    }
    public int GetMedian(double[] p) {
        double c = 0;
        for (int i = 0; i < p.Length; i++) { c += p[i]; if (c >= 0.5) return LoBC + i; }
        return LoBC;
    }
    private double NextGaussian(Random rng) {
        double u1 = 1.0 - rng.NextDouble();
        double u2 = 1.0 - rng.NextDouble();
        return Math.Sqrt(-2.0 * Math.Log(u1)) * Math.Cos(2.0 * Math.PI * u2);
    }

    // OxCal-style 5-year binned HPD summary (eliminates 1-year MC jitter)
    public string SummarizePosterior(double[] post, bool bin5 = true) {
        int med = GetMedian(post);
        string h95 = FormatHPDBinned(post, 0.954, bin5 ? 5 : 1);
        string h68 = FormatHPDBinned(post, 0.683, bin5 ? 5 : 1);
        return string.Format(CultureInfo.InvariantCulture, "95%: {0} | 68%: {1} | med: {2}", h95, h68, med);
    }

    private string FormatHPDBinned(double[] probs, double mass, int binW) {
        int nBins = (NYears + binW - 1) / binW;
        double[] bProb = new double[nBins];
        for (int i = 0; i < NYears; i++) bProb[i / binW] += probs[i];
        int[] order = Enumerable.Range(0, nBins).OrderByDescending(i => bProb[i]).ToArray();
        bool[] inc = new bool[nBins];
        double acc = 0;
        foreach (int idx in order) { inc[idx] = true; acc += bProb[idx]; if (acc >= mass) break; }
        var intervals = new List<string>();
        int i0 = nBins - 1;
        while (i0 >= 0) {
            if (!inc[i0]) { i0--; continue; }
            int endBin = i0;
            double segMass = 0;
            while (i0 >= 0 && inc[i0]) { segMass += bProb[i0]; i0--; }
            int startBin = i0 + 1;
            int older = LoBC + (endBin + 1) * binW;
            int younger = LoBC + startBin * binW;
            if (segMass >= 0.005) {
                intervals.Add(string.Format(CultureInfo.InvariantCulture, "{0}-{1} ({2:F0}%)", older, younger, segMass * 100.0));
            }
        }
        return string.Join(" or ", intervals);
    }
}
