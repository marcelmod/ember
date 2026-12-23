param(
    [string]$Output = "$PSScriptRoot\..\system_files\usr\share\plymouth\themes\ember",
    [int]$Frames = 48
)

Add-Type -AssemblyName System.Drawing
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

public static class Splash
{
    const int Cols = 200, Rows = 66, CellW = 6, CellH = 10, Sub = 4;
    const double Inner = 5.2, Outer = 17.5, Distance = 42, Elevation = 0.15, Tau = Math.PI * 2;
    const string Ramp = " .'`,:;-~+=i!lcvrxszjtfYXCUJLOZQ0mwqpdbkhao*#MW&8%B@$";

    struct Hit { public float R, Phi, Boost, Weight; }

    static double Fract(double v) { return v - Math.Floor(v); }

    static List<Hit> Trace(double sx, double sy)
    {
        var hits = new List<Hit>();
        double ce = Math.Cos(Elevation), se = Math.Sin(Elevation);
        double x = 0, y = -Distance * ce, z = Distance * se;
        double dx = sx, dy = ce + sy * se, dz = -se + sy * ce;
        double n = Math.Sqrt(dx * dx + dy * dy + dz * dz);
        dx /= n; dy /= n; dz /= n;
        double hx = y * dz - z * dy, hy = z * dx - x * dz, hz = x * dy - y * dx;
        double k = -3 * (hx * hx + hy * hy + hz * hz);
        double weight = 1;
        for (int i = 0; i < 4000; i++)
        {
            double r = Math.Sqrt(x * x + y * y + z * z);
            if (r < 2.02) break;
            if (r > Distance + 4) break;
            double dt = Math.Min(0.25, 0.025 * r);
            double a = k / Math.Pow(r, 5);
            double mx = dx + a * x * dt / 2, my = dy + a * y * dt / 2, mz = dz + a * z * dt / 2;
            double nx = x + mx * dt, ny = y + my * dt, nz = z + mz * dt;
            double nr = Math.Sqrt(nx * nx + ny * ny + nz * nz);
            double b = k / Math.Pow(nr, 5);
            dx = mx + b * nx * dt / 2; dy = my + b * ny * dt / 2; dz = mz + b * nz * dt / 2;
            if (z * nz < 0)
            {
                double t = z / (z - nz), px = x + (nx - x) * t, py = y + (ny - y) * t;
                double pr = Math.Sqrt(px * px + py * py);
                if (pr > Inner && pr < Outer)
                {
                    double v = Math.Sqrt(1 / (pr - 2));
                    double len = Math.Sqrt(dx * dx + dy * dy + dz * dz);
                    double toward = -(-py / pr * dx + px / pr * dy) / len;
                    double boost = Math.Sqrt(1 - v * v) / (1 + v * toward) * Math.Sqrt(1 - 2 / pr);
                    Hit h;
                    h.R = (float)pr; h.Phi = (float)Math.Atan2(py, px);
                    h.Boost = (float)Math.Pow(boost, 2.2); h.Weight = (float)weight;
                    hits.Add(h);
                    weight *= 0.35;
                }
            }
            x = nx; y = ny; z = nz;
        }
        return hits;
    }

    static double Emission(Hit h, double t)
    {
        double u = (h.R - Inner) / (Outer - Inner);
        double edge = Math.Min(1, u / 0.04) * Math.Pow(1 - u, 0.8);
        double radial = Math.Pow(Inner / h.R, 1.7) * edge;
        double p = h.Phi, q = h.R;
        double w = 0;
        w += 0.30 * Math.Cos(2 * p - Tau * t + 1.7 * q);
        w += 0.24 * Math.Cos(3 * p - Tau * 2 * t - 2.9 * q + 1.3);
        w += 0.20 * Math.Cos(5 * p - Tau * 2 * t + 4.3 * q + 0.6);
        w += 0.16 * Math.Cos(8 * p - Tau * 3 * t - 6.1 * q + 2.1);
        double rings = 0.75 + 0.25 * Math.Cos(9.5 * q + 1.2 * Math.Cos(2 * p - Tau * t));
        return radial * rings * (1 + 0.75 * w) * h.Boost * h.Weight;
    }

    static Color Heat(double v)
    {
        double[] at = { 0, 0.22, 0.45, 0.68, 0.86, 1 };
        int[,] c = { { 70, 22, 18 }, { 150, 38, 20 }, { 226, 82, 26 }, { 255, 142, 48 }, { 255, 206, 120 }, { 255, 246, 226 } };
        int i = 0;
        while (i < 4 && v > at[i + 1]) i++;
        double t = Math.Max(0, Math.Min(1, (v - at[i]) / (at[i + 1] - at[i])));
        return Color.FromArgb(
            (int)(c[i, 0] + (c[i + 1, 0] - c[i, 0]) * t),
            (int)(c[i, 1] + (c[i + 1, 1] - c[i, 1]) * t),
            (int)(c[i, 2] + (c[i + 1, 2] - c[i, 2]) * t));
    }

    static byte[] Glyph(char ch, Font font)
    {
        var data = new byte[CellW * CellH];
        using (var b = new Bitmap(CellW * 3, CellH * 3))
        using (var g = Graphics.FromImage(b))
        {
            g.Clear(Color.Black);
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            var size = g.MeasureString("M", font, 100, StringFormat.GenericTypographic);
            g.DrawString(ch.ToString(), font, Brushes.White,
                CellW + (CellW - size.Width) / 2, CellH + (CellH - size.Height) / 2, StringFormat.GenericTypographic);
            for (int y = 0; y < CellH; y++)
                for (int x = 0; x < CellW; x++)
                    data[y * CellW + x] = b.GetPixel(x + CellW, y + CellH).R;
        }
        return data;
    }

    public static void Render(string dir, int frames)
    {
        int sw = Cols * Sub, sh = Rows * Sub;
        var rays = new List<Hit>[sw * sh];
        double scale = 0.98 / Cols;
        Parallel.For(0, sh, j =>
        {
            for (int i = 0; i < sw; i++)
            {
                double px = ((i + 0.5) / Sub - Cols / 2.0) * scale;
                double py = -((j + 0.5) / Sub - Rows / 2.0) * scale * CellH / CellW;
                rays[j * sw + i] = Trace(px, py);
            }
        });

        var glyphs = new byte[Ramp.Length][];
        using (var font = new Font("Consolas", 10, FontStyle.Bold, GraphicsUnit.Pixel))
            for (int i = 0; i < Ramp.Length; i++) glyphs[i] = Glyph(Ramp[i], font);

        Parallel.For(0, frames, new ParallelOptions { MaxDegreeOfParallelism = 4 }, f =>
        {
            double t = (double)f / frames;
            int w = Cols * CellW, h = Rows * CellH;
            var pixels = new byte[w * h];
            for (int row = 0; row < Rows; row++)
            {
                for (int col = 0; col < Cols; col++)
                {
                    double sum = 0;
                    bool lit = false;
                    for (int a = 0; a < Sub; a++)
                        for (int b = 0; b < Sub; b++)
                            foreach (var hit in rays[(row * Sub + a) * sw + col * Sub + b]) { sum += Emission(hit, t); lit = true; }
                    double v = 1 - Math.Exp(-4.2 * sum / (Sub * Sub));
                    v = Math.Pow(v, 0.72);
                    if (!lit)
                    {
                        double s = Fract(Math.Sin(row * 127.1 + col * 311.7) * 43758.5453);
                        double cx = (col - Cols / 2.0) * CellW, cy = (row - Rows / 2.0) * CellH;
                        if (s > 0.985 && Math.Sqrt(cx * cx + cy * cy) > 230)
                            v = 0.10 + 0.07 * Math.Cos(Tau * (t + s * 97));
                    }
                    int level = Math.Min(Ramp.Length - 1, (int)(v * Ramp.Length));
                    int heat = Math.Min(15, (int)(v * 16));
                    var mask = glyphs[level];
                    for (int y = 0; y < CellH; y++)
                        for (int x = 0; x < CellW; x++)
                            pixels[(row * CellH + y) * w + col * CellW + x] = (byte)(heat * 16 + (mask[y * CellW + x] >> 4));
                }
            }
            using (var bmp = new Bitmap(w, h, PixelFormat.Format8bppIndexed))
            {
                var pal = bmp.Palette;
                for (int i = 0; i < 256; i++)
                {
                    var c = Heat((i >> 4) / 15.0);
                    int m = i & 15;
                    pal.Entries[i] = Color.FromArgb(c.R * m / 15, c.G * m / 15, c.B * m / 15);
                }
                bmp.Palette = pal;
                var d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format8bppIndexed);
                for (int y = 0; y < h; y++) Marshal.Copy(pixels, y * w, IntPtr.Add(d.Scan0, y * d.Stride), w);
                bmp.UnlockBits(d);
                bmp.Save(Path.Combine(dir, "frame-" + f + ".png"), ImageFormat.Png);
            }
        });

        using (var bmp = new Bitmap(320, 40, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(bmp))
        using (var font = new Font("Consolas", 24, FontStyle.Bold, GraphicsUnit.Pixel))
        using (var brush = new SolidBrush(Color.FromArgb(255, 142, 48)))
        {
            g.TextRenderingHint = TextRenderingHint.AntiAlias;
            var format = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
            g.DrawString("E  M  B  E  R", font, brush, new RectangleF(0, 0, 320, 40), format);
            bmp.Save(Path.Combine(dir, "wordmark.png"), ImageFormat.Png);
        }
    }
}
'@

New-Item -ItemType Directory -Force $Output | Out-Null
[Splash]::Render((Resolve-Path $Output).Path, $Frames)
