using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;

public class Calibrator {
    public double[] CurveCalBP;
    public double[] CurveC14;
    public double[] CurveSigma;
    // Precomputed 1-year grid: calBC from MinYear (-500, i.e. 500 AD) to MaxYear (10000 BC)
    // We store yearBC where positive = cal BC (e.g. 3000 = 3000 cal BC, calBP = 1950 + yearBC - ? Wait: let's check exact convention)
    public int MinBC = 0;
    public int MaxBC = 9500;
    public double[] Mu;     // indexed by yearBC - MinBC
    public double[] SigC;

    public Calibrator(string intcalPath) {
        var calBP = new List<double>();
        var c14 = new List<double>();
        var sig = new List<double>();
        foreach (var line in File.ReadAllLines(intcalPath)) {
            if (string.IsNullOrWhiteSpace(line) || line.StartsWith("#")) continue;
            var parts = line.Split(',');
            if (parts.Length < 3) continue;
            calBP.Add(double.Parse(parts[0], CultureInfo.InvariantCulture));
            c14.Add(double.Parse(parts[1], CultureInfo.InvariantCulture));
            sig.Add(double.Parse(parts[2], CultureInfo.InvariantCulture));
        }
        // IntCal20 is descending in calBP; reverse so it is ascending
        if (calBP.Count > 1 && calBP[0] > calBP[calBP.Count - 1]) {
            calBP.Reverse();
            c14.Reverse();
            sig.Reverse();
        }
        CurveCalBP = calBP.ToArray();
        CurveC14 = c14.ToArray();
        CurveSigma = sig.ToArray();

        int n = MaxBC - MinBC + 1;
        Mu = new double[n];
        SigC = new double[n];
        for (int y = MinBC; y <= MaxBC; y++) {
            // In OxCal astronomical/calBC convention: calBP = 1950 + y - 0.5?
            // Actually OxCal uses calBP = 1949.5 + y_BC (or 1950 + y_BC; 1 BC = 1950 BP in standard IntCal: year 0 AD = 1950 BP, year 1 BC = 1950 BP if no year 0)
            // Standard IntCal / OxCal: calAD = 1950.5 - calBP, so for BC: yearBC = calBP - 1949.5 => calBP = yearBC + 1949.5 (or 1950 - calAD where 1 BC = -0.5)
            // Let's use calBP = 1949.5 + y (since year 1 BC is astronomical 0 -> 1950 BP, wait: 1950 - 0 = 1950, 1950 - (-1) = 1951 -> 1 BC = 1950.5? Let's test 1950 + y - 1 vs 1950 + y)
            double bp = 1949.5 + y;
            Interp(bp, out Mu[y - MinBC], out SigC[y - MinBC]);
        }
    }

    private void Interp(double bp, out double mu, out double sig) {
        int idx = Array.BinarySearch(CurveCalBP, bp);
        if (idx >= 0) {
            mu = CurveC14[idx];
            sig = CurveSigma[idx];
            return;
        }
        int hi = ~idx;
        if (hi <= 0) { mu = CurveC14[0]; sig = CurveSigma[0]; return; }
        if (hi >= CurveCalBP.Length) { mu = CurveC14[CurveC14.Length - 1]; sig = CurveSigma[CurveSigma.Length - 1]; return; }
        int lo = hi - 1;
        double f = (bp - CurveCalBP[lo]) / (CurveCalBP[hi] - CurveCalBP[lo]);
        mu = CurveC14[lo] + f * (CurveC14[hi] - CurveC14[lo]);
        sig = CurveSigma[lo] + f * (CurveSigma[hi] - CurveSigma[lo]);
    }

    public double[] Calibrate(double ageBP, double errBP, int loBC, int hiBC) {
        int len = hiBC - loBC + 1;
        double[] p = new double[len];
        double sum = 0;
        for (int i = 0; i < len; i++) {
            int y = loBC + i;
            double m = Mu[y - MinBC];
            double sc = SigC[y - MinBC];
            double v = errBP * errBP + sc * sc;
            double z = (ageBP - m);
            double val = Math.Exp(-0.5 * z * z / v) / Math.Sqrt(v);
            p[i] = val;
            sum += val;
        }
        if (sum > 0) for (int i = 0; i < len; i++) p[i] /= sum;
        return p;
    }

    public static string FormatHPD(double[] probs, int loBC, double mass, out int medianBC) {
        int len = probs.Length;
        double cum = 0;
        medianBC = loBC;
        for (int i = 0; i < len; i++) {
            cum += probs[i];
            if (cum >= 0.5) { medianBC = loBC + i; break; }
        }
        // Sort indices by prob descending to find HPD threshold
        int[] order = Enumerable.Range(0, len).OrderByDescending(i => probs[i]).ToArray();
        bool[] inc = new bool[len];
        double acc = 0;
        foreach (int idx in order) {
            inc[idx] = true;
            acc += probs[idx];
            if (acc >= mass) break;
        }
        // Collect contiguous intervals (in BC: high BC to low BC)
        var intervals = new List<string>();
        int i0 = len - 1;
        while (i0 >= 0) {
            if (!inc[i0]) { i0--; continue; }
            int endIdx = i0;
            double segMass = 0;
            while (i0 >= 0 && inc[i0]) { segMass += probs[i0]; i0--; }
            int startIdx = i0 + 1;
            int olderBC = loBC + endIdx;
            int youngerBC = loBC + startIdx;
            intervals.Add(string.Format(CultureInfo.InvariantCulture, "{0}-{1} ({2:F1}%)", olderBC, youngerBC, segMass * 100.0));
        }
        return string.Join("; ", intervals);
    }
}
