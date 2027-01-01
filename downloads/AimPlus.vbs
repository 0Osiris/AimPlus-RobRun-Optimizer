Set sh = CreateObject("WScript.Shell")
sh.Environment("PROCESS")("SELF") = WScript.ScriptFullName
sh.Run "powershell -NoProfile -ExecutionPolicy Bypass -STA -Command ""iex ((Get-Content -LiteralPath $env:SELF -Encoding UTF8 | Where-Object { $_.StartsWith([string][char]39 + '~') } | ForEach-Object { $_.Substring(2) }) -join [char]10)""", 0, False
'~Add-Type -AssemblyName System.Windows.Forms, System.Drawing
'~$kaynak = @'
'~using System;
'~using System.Drawing;
'~using System.Drawing.Drawing2D;
'~using System.Drawing.Imaging;
'~using System.Runtime.InteropServices;
'~using System.Windows.Forms;
'~
'~public static class Tema {
'~  public static Color Vurgu2 = Color.FromArgb(255, 106, 0);
'~  public static Color Vurgu = Color.FromArgb(150, 70, 255), Iz = Color.FromArgb(70, 70, 85);
'~}
'~
'~public static class Api {
'~  [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int attr, ref int v, int size);
'~  [DllImport("shell32.dll", CharSet = CharSet.Unicode)] public static extern int SetCurrentProcessExplicitAppUserModelID(string id);
'~  public static void KoyuBaslik(IntPtr h, bool koyu) {
'~    int v = koyu ? 1 : 0;
'~    try { DwmSetWindowAttribute(h, 20, ref v, 4); } catch { }
'~  }
'~  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
'~  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
'~  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
'~  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
'~  [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr h, out RECT r);
'~  [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr h, ref Point p);
'~  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
'~  [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr dc);
'~  [DllImport("gdi32.dll")] static extern bool GetDeviceGammaRamp(IntPtr dc, ushort[] ramp);
'~  [DllImport("gdi32.dll")] static extern bool SetDeviceGammaRamp(IntPtr dc, ushort[] ramp);
'~  [DllImport("Magnification.dll")] public static extern bool MagInitialize();
'~  [DllImport("Magnification.dll")] public static extern bool MagUninitialize();
'~  [DllImport("Magnification.dll")] public static extern bool MagSetFullscreenColorEffect(float[] m);
'~  [StructLayout(LayoutKind.Sequential)] struct RECT { public int L, T, R, B; }
'~
'~  public static Point Center(IntPtr h) {
'~    RECT r; GetClientRect(h, out r);
'~    Point p = new Point((r.R - r.L) / 2, (r.B - r.T) / 2);
'~    ClientToScreen(h, ref p);
'~    return p;
'~  }
'~  public static ushort[] GetRamp() {
'~    ushort[] a = new ushort[768];
'~    IntPtr dc = GetDC(IntPtr.Zero);
'~    bool ok = GetDeviceGammaRamp(dc, a);
'~    ReleaseDC(IntPtr.Zero, dc);
'~    return ok ? a : null;
'~  }
'~  public static bool SetRamp(ushort[] a) {
'~    IntPtr dc = GetDC(IntPtr.Zero);
'~    bool ok = SetDeviceGammaRamp(dc, a);
'~    ReleaseDC(IntPtr.Zero, dc);
'~    return ok;
'~  }
'~}
'~
'~public class Nisan : Form {
'~  [StructLayout(LayoutKind.Sequential)] struct PT { public int X, Y; }
'~  [StructLayout(LayoutKind.Sequential)] struct SZ { public int W, H; }
'~  [StructLayout(LayoutKind.Sequential, Pack = 1)] struct BLEND { public byte Op, Flags, Alpha, Format; }
'~  [DllImport("user32.dll")] static extern bool UpdateLayeredWindow(IntPtr h, IntPtr dst, ref PT pos, ref SZ size, IntPtr src, ref PT srcPos, int key, ref BLEND b, int flags);
'~  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
'~  [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr dc);
'~  [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr dc);
'~  [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr dc, IntPtr o);
'~  [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr o);
'~  [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr dc);
'~
'~  public Nisan() {
'~    FormBorderStyle = FormBorderStyle.None;
'~    ShowInTaskbar = false;
'~    StartPosition = FormStartPosition.Manual;
'~  }
'~  protected override bool ShowWithoutActivation { get { return true; } }
'~  protected override CreateParams CreateParams {
'~    get {
'~      CreateParams p = base.CreateParams;
'~      p.ExStyle |= 0x80000 | 0x20 | 0x80 | 0x8 | 0x08000000;
'~      return p;
'~    }
'~  }
'~
'~  static void Shape(Graphics g, int kind, Color c, float width, float size, float gap, float dot) {
'~    using (Pen p = new Pen(c, width))
'~    using (Brush br = new SolidBrush(c)) {
'~      p.StartCap = LineCap.Round; p.EndCap = LineCap.Round; p.LineJoin = LineJoin.Round;
'~      if (kind == 0 || kind == 1 || kind == 2 || kind == 8) {
'~        float inner = gap, outer = size;
'~        if (kind == 2) { g.RotateTransform(45); }
'~        g.DrawLine(p, -outer, 0, -inner, 0);
'~        g.DrawLine(p, inner, 0, outer, 0);
'~        g.DrawLine(p, 0, inner, 0, outer);
'~        if (kind != 1) g.DrawLine(p, 0, -outer, 0, -inner);
'~        if (kind == 2) { g.RotateTransform(-45); }
'~      }
'~      if (kind == 3 || kind == 8) g.DrawEllipse(p, -size, -size, size * 2, size * 2);
'~      if (kind == 5) g.DrawRectangle(p, -size, -size, size * 2, size * 2);
'~      if (kind == 6) g.DrawPolygon(p, new PointF[] { new PointF(0, -size), new PointF(size * 0.87f, size * 0.5f), new PointF(-size * 0.87f, size * 0.5f) });
'~      if (kind == 7) g.DrawLines(p, new PointF[] { new PointF(-size, size), new PointF(0, 0), new PointF(size, size) });
'~      if (dot > 0) g.FillEllipse(br, -dot, -dot, dot * 2, dot * 2);
'~    }
'~  }
'~
'~  public static Bitmap Render(int n, int kind, int color, int glowColor, int size, int thick, int gap, int glow, int outline, int dot, int angle) {
'~    Bitmap bmp = new Bitmap(n, n, PixelFormat.Format32bppPArgb);
'~    float d = dot;
'~    if (kind == 4 && d < 1) d = Math.Max(2, thick);
'~    using (Graphics g = Graphics.FromImage(bmp)) {
'~      g.SmoothingMode = SmoothingMode.AntiAlias;
'~      g.TranslateTransform(n / 2, n / 2);
'~      g.RotateTransform(angle);
'~      Color gc = Color.FromArgb(glowColor);
'~      for (int i = glow; i >= 1; i--)
'~        Shape(g, kind, Color.FromArgb(Math.Max(6, 70 / glow), gc), thick + i * 2, size, gap, d > 0 ? d + i : 0);
'~      if (outline > 0)
'~        Shape(g, kind, Color.Black, thick + outline * 2, size, gap, d > 0 ? d + outline : 0);
'~      Shape(g, kind, Color.FromArgb(color), thick, size, gap, d);
'~    }
'~    return bmp;
'~  }
'~
'~  public void Draw(Bitmap bmp, int opacity, Point center) {
'~      int n = bmp.Width;
'~      IntPtr screen = GetDC(IntPtr.Zero);
'~      IntPtr mem = CreateCompatibleDC(screen);
'~      IntPtr hb = bmp.GetHbitmap(Color.FromArgb(0));
'~      IntPtr old = SelectObject(mem, hb);
'~      PT pos = new PT(); pos.X = center.X - n / 2; pos.Y = center.Y - n / 2;
'~      SZ sz = new SZ(); sz.W = n; sz.H = n;
'~      PT zero = new PT();
'~      BLEND b = new BLEND(); b.Alpha = (byte)(opacity * 255 / 100); b.Format = 1;
'~      UpdateLayeredWindow(Handle, screen, ref pos, ref sz, mem, ref zero, 0, ref b, 2);
'~      SelectObject(mem, old); DeleteObject(hb); DeleteDC(mem); ReleaseDC(IntPtr.Zero, screen);
'~  }
'~}
'~
'~public class Anahtar : Control {
'~  bool on;
'~  float t;
'~  Timer anim = new Timer();
'~  public event EventHandler Changed;
'~  public Anahtar() {
'~    DoubleBuffered = true; Cursor = Cursors.Hand; SetStyle(ControlStyles.StandardDoubleClick, false);
'~    anim.Interval = 15;
'~    anim.Tick += delegate {
'~      float hedef = on ? 1f : 0f;
'~      t += (hedef - t) * 0.3f;
'~      if (Math.Abs(hedef - t) < 0.02f) { t = hedef; anim.Stop(); }
'~      Invalidate();
'~    };
'~  }
'~  protected override void Dispose(bool d) { if (d) anim.Dispose(); base.Dispose(d); }
'~  public bool Checked {
'~    get { return on; }
'~    set { if (on == value) return; on = value; anim.Start(); if (Changed != null) Changed(this, EventArgs.Empty); }
'~  }
'~  protected override void OnClick(EventArgs e) { Checked = !Checked; base.OnClick(e); }
'~  protected override void OnPaintBackground(PaintEventArgs e) {
'~    Hareketli s = Parent as Hareketli;
'~    if (s == null) { base.OnPaintBackground(e); return; }
'~    Graphics g = e.Graphics; g.Clear(s.BackColor);
'~    GraphicsState durum = g.Save();
'~    g.TranslateTransform(-Left, -Top); s.Ciz(g);
'~    g.Restore(durum);
'~    g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int en = Math.Min(Width, (Height - 6) * 2 + 22 + TextRenderer.MeasureText(Text, Font).Width);
'~    // koseleri olmayan, kenari belirsiz yumusak golge
'~    for (int i = 0; i < 5; i++) {
'~      Rectangle r = new Rectangle(i, i / 2, en - i * 2, Height - 1 - (i / 2) * 2);
'~      using (GraphicsPath yol = new GraphicsPath())
'~      using (SolidBrush b = new SolidBrush(Color.FromArgb(40, s.BackColor))) {
'~        yol.AddArc(r.X, r.Y, r.Height, r.Height, 90, 180); yol.AddArc(r.Right - r.Height, r.Y, r.Height, r.Height, 270, 180); yol.CloseFigure();
'~        g.FillPath(b, yol);
'~      }
'~    }
'~  }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int h = Height - 6, w = h * 2;
'~    Color a = Tema.Iz, v = Tema.Vurgu;
'~    Color ara = Color.FromArgb((int)(a.R + (v.R - a.R) * t), (int)(a.G + (v.G - a.G) * t), (int)(a.B + (v.B - a.B) * t));
'~    using (SolidBrush b = new SolidBrush(ara)) {
'~      g.FillEllipse(b, 0, 3, h, h); g.FillEllipse(b, w - h, 3, h, h); g.FillRectangle(b, h / 2, 3, w - h, h);
'~    }
'~    g.FillEllipse(Brushes.White, 3 + (w - h) * t, 6, h - 6, h - 6);
'~    TextRenderer.DrawText(g, Text, Font, new Rectangle(w + 10, 0, Width - w - 10, Height), ForeColor, TextFormatFlags.VerticalCenter | TextFormatFlags.Left);
'~  }
'~}
'~
'~public class Kaydirici : Control {
'~  public int Min, Max = 100;
'~  int val;
'~  public event EventHandler Changed;
'~  public Kaydirici() { DoubleBuffered = true; Cursor = Cursors.Hand; }
'~  public int Value {
'~    get { return val; }
'~    set { int v = Math.Max(Min, Math.Min(Max, value)); if (v == val) return; val = v; Invalidate(); if (Changed != null) Changed(this, EventArgs.Empty); }
'~  }
'~  int Left0 { get { return Width * 32 / 100; } }
'~  int Right0 { get { return Width - Width * 10 / 100; } }
'~  void Set(int x) { Value = Min + (int)Math.Round((double)(x - Left0) * (Max - Min) / (Right0 - Left0)); }
'~  protected override void OnMouseDown(MouseEventArgs e) { Set(e.X); base.OnMouseDown(e); }
'~  protected override void OnMouseMove(MouseEventArgs e) { if (e.Button == MouseButtons.Left) Set(e.X); base.OnMouseMove(e); }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int y = Height / 2;
'~    int x = Left0 + (int)((double)(val - Min) * (Right0 - Left0) / Math.Max(1, Max - Min));
'~    TextRenderer.DrawText(g, Text, Font, new Rectangle(0, 0, Left0 - 8, Height), ForeColor, TextFormatFlags.VerticalCenter | TextFormatFlags.Left);
'~    TextRenderer.DrawText(g, val.ToString(), Font, new Rectangle(Right0 + 4, 0, Width - Right0 - 4, Height), ForeColor, TextFormatFlags.VerticalCenter | TextFormatFlags.Right);
'~    using (Pen back = new Pen(Tema.Iz, 4)) g.DrawLine(back, Left0, y, Right0, y);
'~    using (Pen front = new Pen(Tema.Vurgu, 4)) g.DrawLine(front, Left0, y, x, y);
'~    g.FillEllipse(Brushes.White, x - 8, y - 8, 16, 16);
'~    using (Pen ring = new Pen(Tema.Vurgu, 2)) g.DrawEllipse(ring, x - 8, y - 8, 16, 16);
'~  }
'~}
'~
'~public class KurucuKarti : Control {
'~  public string Ust = "", Ad = "", Alt = "";
'~  float faz, hover;
'~  bool uzerinde;
'~  Timer anim = new Timer();
'~  public KurucuKarti() {
'~    DoubleBuffered = true; Cursor = Cursors.Hand;
'~    SetStyle(ControlStyles.Selectable, true); TabStop = true;
'~    anim.Interval = 30;
'~    anim.Tick += delegate {
'~      faz = (faz + 1f) % 3600f;
'~      hover += ((uzerinde || Focused ? 1f : 0f) - hover) * 0.2f;
'~      if (Visible) Invalidate();
'~    };
'~    anim.Start();
'~  }
'~  protected override void Dispose(bool d) { if (d) anim.Dispose(); base.Dispose(d); }
'~  protected override void OnMouseEnter(EventArgs e) { uzerinde = true; base.OnMouseEnter(e); }
'~  protected override void OnMouseLeave(EventArgs e) { uzerinde = false; base.OnMouseLeave(e); }
'~  protected override void OnKeyDown(KeyEventArgs e) {
'~    if (e.KeyCode == Keys.Enter || e.KeyCode == Keys.Space) OnClick(EventArgs.Empty);
'~    base.OnKeyDown(e);
'~  }
'~  static GraphicsPath Yol(RectangleF r, float c) {
'~    GraphicsPath p = new GraphicsPath();
'~    p.AddArc(r.X, r.Y, c, c, 180, 90); p.AddArc(r.Right - c, r.Y, c, c, 270, 90);
'~    p.AddArc(r.Right - c, r.Bottom - c, c, c, 0, 90); p.AddArc(r.X, r.Bottom - c, c, c, 90, 90);
'~    p.CloseFigure(); return p;
'~  }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    float s = Width / 196f;
'~    Color mor = Color.FromArgb(160, 40, 255), turuncu = Color.FromArgb(255, 130, 20);
'~    RectangleF r = new RectangleF(2, 2, Width - 5, Height - 5);
'~    using (GraphicsPath yol = Yol(r, 18 * s)) {
'~      using (LinearGradientBrush ic = new LinearGradientBrush(r, Color.FromArgb(62 + (int)(30 * hover), 14, 112 + (int)(40 * hover)), Color.FromArgb(22, 10, 34), 60f))
'~        g.FillPath(ic, yol);
'~      GraphicsState durum = g.Save();
'~      g.SetClip(yol);
'~      float x = (faz * 5f) % (Width * 3f) - Width;
'~      PointF[] isik = { new PointF(x, 0), new PointF(x + 26 * s, 0), new PointF(x - 4 * s, Height), new PointF(x - 30 * s, Height) };
'~      using (SolidBrush b = new SolidBrush(Color.FromArgb(26 + (int)(20 * hover), 255, 255, 255))) g.FillPolygon(b, isik);
'~      // logodaki nabiz cizgisi
'~      float y = Height - 17 * s, bas = (faz * 3f) % (Width + 60f) - 30f;
'~      PointF[] nabiz = new PointF[Width / 3 + 1];
'~      for (int i = 0; i < nabiz.Length; i++) {
'~        float px = i * 3f, u = (px - bas) / (30f * s), yuk = 0;
'~        if (Math.Abs(u) < 1) yuk = (float)(Math.Sin(u * Math.PI * 2.5) * (1 - Math.Abs(u))) * 12f * s;
'~        nabiz[i] = new PointF(px, y - yuk);
'~      }
'~      using (Pen p = new Pen(Color.FromArgb(150, turuncu), 1.6f * s)) g.DrawLines(p, nabiz);
'~      g.Restore(durum);
'~      using (LinearGradientBrush kenar = new LinearGradientBrush(r, mor, turuncu, faz * 3f))
'~      using (Pen p = new Pen(kenar, (2f + 1.5f * hover) * s)) g.DrawPath(p, yol);
'~    }
'~    int m = (int)(12 * s);
'~    float sh = Height / 102f; // dikey yerleşim kartın gerçek yüksekliğine göre ölçeklenir, küçültülünce kırpılmaz
'~    using (Font kucuk = new Font("Trebuchet MS", Math.Max(6.5f, 7.5f * Math.Min(1f, sh + 0.25f)), FontStyle.Bold))
'~    using (Font buyuk = new Font("Trebuchet MS", Math.Max(10.5f, 13f * Math.Min(1f, sh + 0.2f)), FontStyle.Bold))
'~    using (Font alt = new Font("Trebuchet MS", Math.Max(7f, 8.5f * Math.Min(1f, sh + 0.2f)))) {
'~      TextFormatFlags f = TextFormatFlags.Left | TextFormatFlags.EndEllipsis | TextFormatFlags.NoPrefix;
'~      TextRenderer.DrawText(g, Ust, kucuk, new Rectangle(m, (int)(11 * sh), Width - 2 * m, (int)(18 * sh)), Color.FromArgb(255, 170, 60), f);
'~      TextRenderer.DrawText(g, Ad, buyuk, new Rectangle(m, (int)(30 * sh), Width - 2 * m, (int)(30 * sh)), Color.White, f);
'~      TextRenderer.DrawText(g, Alt + (uzerinde ? "  \u2192" : "  \u203A"), alt, new Rectangle(m, (int)(63 * sh), Width - 2 * m, (int)(20 * sh)), Color.FromArgb(214, 196, 244), f);
'~    }
'~  }
'~}
'~
'~public class Baslik : Control {
'~  public string Alt = "";
'~  float faz; Timer t = new Timer();
'~  public Baslik() {
'~    DoubleBuffered = true; t.Interval = 50;
'~    t.Tick += delegate { if (Visible && Form.ActiveForm != null) { faz += 0.06f; Invalidate(); } };
'~    t.Start();
'~  }
'~  protected override void Dispose(bool d) { if (d) t.Dispose(); base.Dispose(d); }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    float s = Height / 48f;
'~    using (LinearGradientBrush b = new LinearGradientBrush(ClientRectangle, Tema.Vurgu, Tema.Vurgu2, 0f))
'~      g.FillRectangle(b, ClientRectangle);
'~    for (int k = 0; k < 3; k++) {
'~      PointF[] p = new PointF[41];
'~      for (int i = 0; i <= 40; i++)
'~        p[i] = new PointF(Width * i / 40f, Height * 0.6f + (float)Math.Sin(i * 0.28 + faz * (1 + k * 0.4) + k * 2) * Height * 0.24f);
'~      using (Pen w = new Pen(Color.FromArgb(70 - k * 18, 255, 255, 255), 1.5f * s)) g.DrawCurve(w, p);
'~    }
'~    using (Font f = new Font("Trebuchet MS", 14f, FontStyle.Bold))
'~    using (Font k = new Font("Trebuchet MS", 8.5f)) {
'~      TextRenderer.DrawText(g, Text, f, new Point((int)(10 * s), 0), Color.White);
'~      TextRenderer.DrawText(g, Alt, k, new Point((int)(12 * s), (int)(28 * s)), Color.White);
'~    }
'~  }
'~}
'~
'~public class Hareketli : Panel {
'~  float[] n = new float[36 * 4]; float faz; Timer t = new Timer();
'~  public Hareketli() {
'~    DoubleBuffered = true;
'~    Random r = new Random();
'~    for (int i = 0; i < n.Length; i += 4) {
'~      n[i] = (float)r.NextDouble(); n[i + 1] = (float)r.NextDouble();
'~      n[i + 2] = (float)(r.NextDouble() - 0.5) * 0.003f; n[i + 3] = (float)(r.NextDouble() - 0.5) * 0.003f;
'~    }
'~    t.Interval = 50;
'~    t.Tick += delegate {
'~      if (!Visible || Form.ActiveForm == null) return;
'~      faz += 0.02f;
'~      for (int i = 0; i < n.Length; i += 4) { n[i] = (n[i] + n[i + 2] + 1f) % 1f; n[i + 1] = (n[i + 1] + n[i + 3] + 1f) % 1f; }
'~      Invalidate(false);
'~      foreach (Control c in Controls) if (c is Anahtar || c is Kart) c.Invalidate();
'~    };
'~    t.Start();
'~  }
'~  protected override void Dispose(bool d) { if (d) t.Dispose(); base.Dispose(d); }
'~  void Isik(Graphics g, float x, float y, float r, Color c) {
'~    using (GraphicsPath p = new GraphicsPath()) {
'~      p.AddEllipse(x - r, y - r, r * 2, r * 2);
'~      using (PathGradientBrush b = new PathGradientBrush(p)) {
'~        b.CenterColor = Color.FromArgb(55, c); b.SurroundColors = new Color[] { Color.FromArgb(0, c) };
'~        g.FillPath(b, p);
'~      }
'~    }
'~  }
'~  protected override void OnPaint(PaintEventArgs e) { Ciz(e.Graphics); }
'~  public void Ciz(Graphics g) {
'~    g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int W = Width, H = Height;
'~    Isik(g, W * (0.8f + 0.15f * (float)Math.Sin(faz)), H * 0.1f, W * 0.4f, Tema.Vurgu);
'~    Isik(g, W * (0.2f + 0.15f * (float)Math.Cos(faz * 0.7f)), H * 0.95f, W * 0.4f, Tema.Vurgu2);
'~    using (SolidBrush b = new SolidBrush(Color.FromArgb(150, Tema.Vurgu)))
'~    using (Pen p = new Pen(Color.FromArgb(55, Tema.Vurgu))) {
'~      for (int i = 0; i < n.Length; i += 4) {
'~        float x = n[i] * W, y = n[i + 1] * H;
'~        g.FillEllipse(b, x - 2.5f, y - 2.5f, 5, 5);
'~        for (int j = i + 4; j < n.Length; j += 4) {
'~          float u = n[j] * W, v = n[j + 1] * H;
'~          if ((u - x) * (u - x) + (v - y) * (v - y) < W * W / 40) g.DrawLine(p, x, y, u, v);
'~        }
'~      }
'~    }
'~    TextFormatFlags bicim = TextFormatFlags.WordBreak | TextFormatFlags.NoPrefix;
'~    foreach (Control c in Controls) {
'~      if (!"yumusak".Equals(c.Tag) || c.Text.Length == 0) continue;
'~      Size o = TextRenderer.MeasureText(g, c.Text, c.Font, c.Size, bicim);
'~      // ic ice yari saydam katmanlar: kenari belirsiz, yumusak golge
'~      for (int i = 7; i >= 0; i--) {
'~        Rectangle r = new Rectangle(c.Left - 4 - i * 2, c.Top - 2 - i, o.Width + 8 + i * 4, o.Height + 4 + i * 2);
'~        int d = r.Height;
'~        using (GraphicsPath yol = new GraphicsPath())
'~        using (SolidBrush b = new SolidBrush(Color.FromArgb(34, BackColor))) {
'~          yol.AddArc(r.X, r.Y, d, d, 90, 180); yol.AddArc(r.Right - d, r.Y, d, d, 270, 180); yol.CloseFigure();
'~          g.FillPath(b, yol);
'~        }
'~      }
'~      TextRenderer.DrawText(g, c.Text, c.Font, c.Bounds, c.ForeColor, bicim);
'~    }
'~  }
'~}
'~
'~public static class Cam {
'~  // kartın arkasında sayfanın hareketli ağı hafifçe görünsün diye
'~  public static void Ciz(Graphics g, Control c, GraphicsPath yol, Color zemin) {
'~    Hareketli s = c.Parent as Hareketli;
'~    if (s != null) {
'~      GraphicsState durum = g.Save();
'~      g.SetClip(yol);
'~      g.TranslateTransform(-c.Left, -c.Top);
'~      s.Ciz(g);
'~      g.Restore(durum);
'~      using (SolidBrush b = new SolidBrush(Color.FromArgb(218, zemin))) g.FillPath(b, yol);
'~    } else {
'~      using (SolidBrush b = new SolidBrush(zemin)) g.FillPath(b, yol);
'~    }
'~  }
'~}
'~
'~public class Kart : Panel {
'~  public Kart() { DoubleBuffered = true; ResizeRedraw = true; }
'~  protected override void OnPaintBackground(PaintEventArgs e) {
'~    Graphics g = e.Graphics;
'~    g.Clear(Parent == null ? BackColor : Parent.BackColor);
'~    g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int c = Math.Max(16, Width / 40);
'~    using (GraphicsPath p = new GraphicsPath()) {
'~      p.AddArc(0, 0, c, c, 180, 90); p.AddArc(Width - c - 1, 0, c, c, 270, 90);
'~      p.AddArc(Width - c - 1, Height - c - 1, c, c, 0, 90); p.AddArc(0, Height - c - 1, c, c, 90, 90);
'~      p.CloseFigure();
'~      Cam.Ciz(g, this, p, BackColor);
'~      using (Pen k = new Pen(Color.FromArgb(120, Tema.Iz))) g.DrawPath(k, p);
'~    }
'~  }
'~}
'~
'~public class LisansKart : Kart {
'~  public string Buyuk = "", Alt2 = "", Kod = ""; public float Oran = 1f; public Color Ton = Color.White;
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    float s = Height / 120f;
'~    using (GraphicsPath parilti = new GraphicsPath()) {
'~      parilti.AddEllipse(-Width * 0.1f, -Height * 0.7f, Width * 0.85f, Height * 2.4f);
'~      using (PathGradientBrush b = new PathGradientBrush(parilti)) {
'~        b.CenterColor = Color.FromArgb(55, Ton); b.SurroundColors = new[] { Color.FromArgb(0, Ton) };
'~        g.FillPath(b, parilti);
'~      }
'~    }
'~    float d = Height * 0.66f, cx = 18 * s + d / 2f, cy = Height / 2f;
'~    RectangleF ring = new RectangleF(cx - d / 2, cy - d / 2, d, d);
'~    using (Pen iz = new Pen(Color.FromArgb(55, Tema.Iz), 6f * s)) g.DrawEllipse(iz, ring);
'~    if (Oran >= 0f) {
'~      using (Pen p = new Pen(Ton, 6f * s) { StartCap = LineCap.Round, EndCap = LineCap.Round })
'~        g.DrawArc(p, ring, -90, 360f * Math.Max(0.015f, Math.Min(1f, Oran)));
'~    } else {
'~      using (Pen p = new Pen(Ton, 6f * s)) g.DrawEllipse(p, ring);
'~    }
'~    using (Font bf = new Font("Trebuchet MS", 14f * Math.Max(0.7f, s), FontStyle.Bold))
'~      TextRenderer.DrawText(g, Buyuk, bf, Rectangle.Round(ring), Ton, TextFormatFlags.HorizontalCenter | TextFormatFlags.VerticalCenter);
'~    int tx = (int)(cx + d / 2f + 20 * s);
'~    using (Font af = new Font("Trebuchet MS", 10.5f, FontStyle.Bold))
'~    using (Font mf = new Font("Consolas", 8.75f))
'~      TextRenderer.DrawText(g, Alt2, af, new Rectangle(tx, (int)(cy - 28 * s), Width - tx - 16, (int)(46 * s)), ForeColor, TextFormatFlags.Left | TextFormatFlags.WordBreak);
'~    using (Font mf = new Font("Consolas", 8.75f))
'~      TextRenderer.DrawText(g, Kod, mf, new Rectangle(tx, (int)(cy + 18 * s), Width - tx - 16, 22), Color.FromArgb(205, ForeColor), TextFormatFlags.Left);
'~  }
'~}
'~
'~public class SecimKarti : Control {
'~  public string Alt = ""; public int Cubuk = -1; bool uzerinde;
'~  public SecimKarti() {
'~    DoubleBuffered = true; ResizeRedraw = true; Cursor = Cursors.Hand;
'~    SetStyle(ControlStyles.Selectable, true); SetStyle(ControlStyles.StandardDoubleClick, false); TabStop = true;
'~  }
'~  protected override void OnMouseEnter(EventArgs e) { uzerinde = true; Invalidate(); base.OnMouseEnter(e); }
'~  protected override void OnMouseLeave(EventArgs e) { uzerinde = false; Invalidate(); base.OnMouseLeave(e); }
'~  protected override void OnBackColorChanged(EventArgs e) { Invalidate(); base.OnBackColorChanged(e); }
'~  protected override void OnKeyDown(KeyEventArgs e) {
'~    if (e.KeyCode == Keys.Enter || e.KeyCode == Keys.Space) OnClick(EventArgs.Empty);
'~    base.OnKeyDown(e);
'~  }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    g.Clear(Parent == null ? BackColor : Parent.BackColor);
'~    bool secili = BackColor.ToArgb() == Tema.Vurgu.ToArgb();
'~    int c = Math.Max(14, Height / 5);
'~    Rectangle r = new Rectangle(1, 1, Width - 3, Height - 3);
'~    using (GraphicsPath p = new GraphicsPath()) {
'~      p.AddArc(r.X, r.Y, c, c, 180, 90); p.AddArc(r.Right - c, r.Y, c, c, 270, 90);
'~      p.AddArc(r.Right - c, r.Bottom - c, c, c, 0, 90); p.AddArc(r.X, r.Bottom - c, c, c, 90, 90); p.CloseFigure();
'~      if (secili) { using (LinearGradientBrush b = new LinearGradientBrush(ClientRectangle, Tema.Vurgu, Tema.Vurgu2, 35f)) g.FillPath(b, p); }
'~      else { Cam.Ciz(g, this, p, BackColor); }
'~      if (uzerinde || Focused) using (Pen k = new Pen(secili ? Color.White : Tema.Vurgu, 2f)) g.DrawPath(k, p);
'~    }
'~    Color yazi = secili ? Color.White : ForeColor;
'~    TextFormatFlags f = TextFormatFlags.HorizontalCenter | TextFormatFlags.EndEllipsis;
'~    float s = Height / (Cubuk >= 0 ? 96f : 56f);
'~    using (Font a = new Font("Trebuchet MS", 13f, FontStyle.Bold))
'~    using (Font k = new Font("Trebuchet MS", 8.5f)) {
'~      TextRenderer.DrawText(g, Text, a, new Rectangle(0, (int)((Cubuk >= 0 ? 12 : 5) * s), Width, (int)(28 * s)), yazi, f);
'~      TextRenderer.DrawText(g, Alt, k, new Rectangle(0, (int)((Cubuk >= 0 ? 44 : 33) * s), Width, (int)(20 * s)), yazi, f);
'~    }
'~    if (Cubuk < 0) return;
'~    // görüntü kalitesi göstergesi
'~    int en = Width / 8, x = (Width - (en * 4 + 12)) / 2;
'~    for (int i = 0; i < 4; i++)
'~      using (SolidBrush b = new SolidBrush(i < Cubuk ? (secili ? Color.White : Tema.Vurgu) : Color.FromArgb(70, yazi)))
'~        g.FillRectangle(b, x + i * (en + 4), (int)(74 * s), en, (int)(6 * s));
'~  }
'~}
'~
'~public class AyarTablosu : Control {
'~  public AyarTablosu() { DoubleBuffered = true; ResizeRedraw = true; }
'~  protected override void OnTextChanged(EventArgs e) { Invalidate(); base.OnTextChanged(e); }
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics;
'~    TextFormatFlags orta = TextFormatFlags.VerticalCenter | TextFormatFlags.EndEllipsis;
'~    if (Text.IndexOf('|') < 0) {
'~      TextRenderer.DrawText(g, Text, Font, ClientRectangle, ForeColor, orta | TextFormatFlags.HorizontalCenter | TextFormatFlags.WordBreak);
'~      return;
'~    }
'~    string[] satir = Text.Split('\n');
'~    int yari = (satir.Length + 1) / 2, h = Height / Math.Max(1, yari), w = Width / 2;
'~    using (Font kalin = new Font(Font, FontStyle.Bold))
'~    using (Pen cizgi = new Pen(Color.FromArgb(90, Tema.Iz)))
'~      for (int i = 0; i < satir.Length; i++) {
'~        string[] p = satir[i].Split('|');
'~        if (p.Length < 2) continue;
'~        int x = i / yari * w, y = i % yari * h;
'~        TextRenderer.DrawText(g, p[0], Font, new Rectangle(x + 4, y, w - 112, h), ForeColor, orta);
'~        TextRenderer.DrawText(g, p[1], kalin, new Rectangle(x + w - 108, y, 92, h), Tema.Vurgu, orta | TextFormatFlags.Right);
'~        g.DrawLine(cizgi, x + 6, y + h - 1, x + w - 16, y + h - 1);
'~      }
'~  }
'~}
'~
'~public class EkranOnizleme : Kart {
'~  public float Oran = 4f / 3f, Monitor = 16f / 9f; public string Sol = "", Sag = "";
'~  protected override void OnPaint(PaintEventArgs e) {
'~    Graphics g = e.Graphics; g.SmoothingMode = SmoothingMode.AntiAlias;
'~    int w = (Width - 36) / 2, ust = Height / 8, h = Math.Min((int)(w / Monitor), Height - ust - 10);
'~    w = (int)(h * Monitor);
'~    int bosluk = (Width - w * 2) / 3;
'~    using (Font f = new Font("Trebuchet MS", 9f, FontStyle.Bold))
'~      for (int i = 0; i < 2; i++) {
'~        Rectangle r = new Rectangle(bosluk + i * (w + bosluk), ust, w, h);
'~        float k = i == 0 ? 1f : Monitor / Oran, cx = r.X + w / 2f, cy = r.Y + h / 2f, b = h / 10f;
'~        GraphicsState durum = g.Save();
'~        g.SetClip(r);
'~        using (LinearGradientBrush z = new LinearGradientBrush(r, Color.FromArgb(34, 30, 56), Color.FromArgb(12, 10, 22), 90f)) g.FillRectangle(z, r);
'~        g.TranslateTransform(cx, cy); g.ScaleTransform(k, 1f);
'~        using (Pen izgara = new Pen(Color.FromArgb(60, Tema.Vurgu), 1f))
'~          for (int j = -8; j <= 8; j++) {
'~            g.DrawLine(izgara, j * b * 0.4f, b, j * b * 2.6f, h / 2f);
'~            if (j >= 1 && j <= 4) g.DrawLine(izgara, -w, b + j * j * b * 0.25f, w, b + j * j * b * 0.25f);
'~          }
'~        using (Pen halka = new Pen(Tema.Vurgu2, 2f)) g.DrawEllipse(halka, -b * 3.4f, -b * 2.5f, b * 2.4f, b * 2.4f);
'~        using (SolidBrush beden = new SolidBrush(Color.FromArgb(225, Tema.Vurgu))) {
'~          g.FillEllipse(beden, b * 1.1f, -b * 2.6f, b * 1.5f, b * 1.5f);
'~          g.FillPie(beden, b * 0.3f, -b * 0.9f, b * 3.1f, b * 6f, 180, 180);
'~        }
'~        g.Restore(durum);
'~        using (Pen p = new Pen(i == 0 ? Tema.Iz : Tema.Vurgu, 2f)) g.DrawRectangle(p, r);
'~        TextRenderer.DrawText(g, i == 0 ? Sol : Sag, f, new Point(r.X - 3, 6), ForeColor);
'~      }
'~  }
'~}
'~
'~public static class Sahne {
'~  public static string OnceYazi = "\u00D6NCE", SonraYazi = "SONRA";
'~  public static Bitmap Renkli(Bitmap src, float[] m, ushort[] ramp) {
'~    Bitmap o = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
'~    float[][] r = new float[5][];
'~    for (int i = 0; i < 5; i++) { r[i] = new float[5]; Array.Copy(m, i * 5, r[i], 0, 5); }
'~    using (Graphics g = Graphics.FromImage(o))
'~    using (ImageAttributes ia = new ImageAttributes()) {
'~      ia.SetColorMatrix(new ColorMatrix(r));
'~      g.DrawImage(src, new Rectangle(0, 0, o.Width, o.Height), 0, 0, src.Width, src.Height, GraphicsUnit.Pixel, ia);
'~    }
'~    BitmapData d = o.LockBits(new Rectangle(0, 0, o.Width, o.Height), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
'~    byte[] p = new byte[d.Stride * o.Height];
'~    Marshal.Copy(d.Scan0, p, 0, p.Length);
'~    for (int i = 0; i < p.Length; i += 4)
'~      for (int c = 0; c < 3; c++) p[i + c] = (byte)(ramp[(2 - c) * 256 + p[i + c]] >> 8);
'~    Marshal.Copy(p, 0, d.Scan0, p.Length);
'~    o.UnlockBits(d);
'~    // sol yarı: orijinal görüntü
'~    using (Graphics g = Graphics.FromImage(o))
'~    using (Font f = new Font("Trebuchet MS", 10f, FontStyle.Bold)) {
'~      int h = o.Width / 2;
'~      g.DrawImage(src, new Rectangle(0, 0, h, o.Height), new Rectangle(0, 0, h, o.Height), GraphicsUnit.Pixel);
'~      g.FillRectangle(Brushes.White, h - 1, 0, 2, o.Height);
'~      g.FillRectangle(Brushes.Black, 8, 8, 66, 24); g.DrawString(OnceYazi, f, Brushes.White, 14, 10);
'~      g.FillRectangle(Brushes.Black, o.Width - 76, 8, 68, 24); g.DrawString(SonraYazi, f, Brushes.White, o.Width - 68, 10);
'~    }
'~    return o;
'~  }
'~  public static Bitmap Nisanli(Bitmap src, Bitmap nisan, int opak, int dx, int dy) {
'~    Bitmap o = new Bitmap(src.Width, src.Height);
'~    using (Graphics g = Graphics.FromImage(o))
'~    using (ImageAttributes ia = new ImageAttributes()) {
'~      g.DrawImage(src, 0, 0, src.Width, src.Height);
'~      ColorMatrix cm = new ColorMatrix(); cm.Matrix33 = opak / 100f; ia.SetColorMatrix(cm);
'~      g.DrawImage(nisan, new Rectangle((o.Width - nisan.Width) / 2 + dx, (o.Height - nisan.Height) / 2 + dy, nisan.Width, nisan.Height), 0, 0, nisan.Width, nisan.Height, GraphicsUnit.Pixel, ia);
'~    }
'~    return o;
'~  }
'~}
'~
'~public static class Ekran {
'~  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
'~  public struct DEVMODE {
'~    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmDeviceName;
'~    public short dmSpecVersion, dmDriverVersion, dmSize, dmDriverExtra;
'~    public int dmFields, dmPositionX, dmPositionY, dmDisplayOrientation, dmDisplayFixedOutput;
'~    public short dmColor, dmDuplex, dmYResolution, dmTTOption, dmCollate;
'~    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dmFormName;
'~    public short dmLogPixels;
'~    public int dmBitsPerPel, dmPelsWidth, dmPelsHeight, dmDisplayFlags, dmDisplayFrequency;
'~    public int dmICMMethod, dmICMIntent, dmMediaType, dmDitherType, dmReserved1, dmReserved2, dmPanningWidth, dmPanningHeight;
'~  }
'~  [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern bool EnumDisplaySettings(string dev, int mode, ref DEVMODE dm);
'~  [DllImport("user32.dll", CharSet = CharSet.Ansi)] static extern int ChangeDisplaySettings(ref DEVMODE dm, int flags);
'~  [DllImport("user32.dll", CharSet = CharSet.Ansi, EntryPoint = "ChangeDisplaySettings")] static extern int ResetDisplay(IntPtr dm, int flags);
'~
'~  static bool Find(int w, int h, out DEVMODE best) {
'~    best = new DEVMODE(); bool found = false;
'~    DEVMODE dm = new DEVMODE(); dm.dmSize = (short)Marshal.SizeOf(typeof(DEVMODE));
'~    for (int i = 0; EnumDisplaySettings(null, i, ref dm); i++)
'~      if (dm.dmPelsWidth == w && dm.dmPelsHeight == h && dm.dmBitsPerPel == 32 && (!found || dm.dmDisplayFrequency > best.dmDisplayFrequency)) { best = dm; found = true; }
'~    return found;
'~  }
'~  public static bool Supported(int w, int h) { DEVMODE d; return Find(w, h, out d); }
'~  public static int LastCode;
'~  public static bool Set(int w, int h) {
'~    DEVMODE d;
'~    if (!Find(w, h, out d)) { LastCode = -99; return false; }
'~    int basic = 0x40000 | 0x80000 | 0x100000;
'~    int[] tries = { basic | 0x400000 | 0x20000000, basic | 0x400000, basic };
'~    for (int round = 0; round < 2; round++) {
'~      foreach (int fields in tries) {
'~        d.dmFields = fields;
'~        d.dmDisplayFixedOutput = 1;
'~        LastCode = ChangeDisplaySettings(ref d, 0);
'~        if (LastCode == 0) return true;
'~      }
'~      Reset();
'~      System.Threading.Thread.Sleep(800);
'~    }
'~    return false;
'~  }
'~  public static void Reset() { ResetDisplay(IntPtr.Zero, 0); }
'~}
'~
'~public static class Renkler {
'~  static double[,] Mul(double[,] a, double[,] b) {
'~    double[,] c = new double[3, 3];
'~    for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) for (int k = 0; k < 3; k++) c[i, j] += a[i, k] * b[k, j];
'~    return c;
'~  }
'~  public static float[] Matris(double sat, double con, double bri, double hue, double r, double g, double b) {
'~    double[] lum = { 0.213, 0.715, 0.072 };
'~    double[,] s = new double[3, 3];
'~    for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) s[i, j] = (1 - sat) * lum[j] + (i == j ? sat : 0);
'~    double cs = Math.Cos(hue * Math.PI / 180), sn = Math.Sin(hue * Math.PI / 180);
'~    double[,] h = {
'~      { .213 + cs * .787 - sn * .213, .715 - cs * .715 - sn * .715, .072 - cs * .072 + sn * .928 },
'~      { .213 - cs * .213 + sn * .143, .715 + cs * .285 + sn * .140, .072 - cs * .072 - sn * .283 },
'~      { .213 - cs * .213 - sn * .787, .715 - cs * .715 + sn * .715, .072 + cs * .928 + sn * .072 } };
'~    double[,] m = Mul(h, s);
'~    double[] ton = { r, g, b };
'~    float[] o = new float[25];
'~    for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) o[i * 5 + j] = (float)(m[j, i] * con * ton[j]);
'~    for (int j = 0; j < 3; j++) o[20 + j] = (float)((0.5 * (1 - con) + bri) * ton[j]);
'~    o[18] = 1; o[24] = 1;
'~    return o;
'~  }
'~  public static ushort[] Ramp(int dark, int gamma, int split) {
'~    ushort[] a = new ushort[768];
'~    double ex = 1.0 / ((1 + dark * 0.006) * (gamma / 100.0));
'~    for (int i = 0; i < 256; i++) {
'~      double v = Math.Pow(i / 255.0, ex);
'~      double k = split * 0.006 * v * (1 - v) * (2 * v - 1);
'~      for (int c = 0; c < 3; c++) {
'~        double o = v + (c == 0 ? k : c == 2 ? -k : 0);
'~        a[c * 256 + i] = (ushort)Math.Round(Math.Max(0, Math.Min(1, o)) * 65535);
'~      }
'~    }
'~    return a;
'~  }
'~}
'~
'~'@
'~try { Add-Type -TypeDefinition $kaynak -ReferencedAssemblies System.Windows.Forms, System.Drawing -IgnoreWarnings }
'~catch { $null = [Windows.Forms.MessageBox]::Show("Program başlatılamadı:`n$_"); exit }
'~
'~# ===== KURUCU BİLGİLERİ: burayı kendine göre doldur =====
'~$KurucuAd = 'AimPlus Owner'
'~$KurucuId = '1521494443247534181'
'~$DiscordDavet = 'https://discord.gg/Zfgbjx66MR'
'~$KurucuGithub = 'https://github.com/0Osiris'
'~$WebSite = 'https://0osiris.github.io/AimPlus/'
'~$KeyTalepSayfasi = 'https://0osiris.github.io/AimPlus/pages/ticket.html'
'~$Surum = '1.1.0'          # her yeni paket çıkardığında bunu artır, örn: '1.2.0'
'~$GuncelAdresi = 'https://0osiris.github.io/AimPlus/surum.json'       # güncelleme bilgi adresin (JSON); boşsa güncelleme kontrolü hiç çalışmaz
'~# JSON formatı: {"surum":"1.1.0","notlar":"...","vbs_url":"https://.../AimPlus.vbs","vbs_sha256":"...","exe_url":"https://.../AimPlus.exe","exe_sha256":"..."}
'~# ========================================================
'~
'~$null = [Api]::SetCurrentProcessExplicitAppUserModelID('AimPlus.Panel')
'~$null = [Api]::SetProcessDPIAware()
'~$tek = New-Object Threading.Mutex($false, 'AimPlusTekKopya')
'~try { $ilk = $tek.WaitOne(3000) } catch [Threading.AbandonedMutexException] { $ilk = $true }
'~if (-not $ilk) { $null = [Windows.Forms.MessageBox]::Show('AimPlus zaten açık (sistem tepsisine bak). / AimPlus is already running.', 'AimPlus'); exit }
'~[Windows.Forms.Application]::EnableVisualStyles()
'~
'~$dir = Join-Path $env:APPDATA 'RobRunPanel'
'~New-Item -ItemType Directory -Force -Path $dir | Out-Null
'~$ayarDosya = Join-Path $dir 'ayar2.json'
'~$planDosya = Join-Path $dir 'plan.txt'
'~$gammaDosya = Join-Path $dir 'gamma.txt'
'~$regDosya = Join-Path $dir 'kayit.json'
'~
'~function Reg-Geri {
'~  if (-not (Test-Path $regDosya)) { return }
'~  foreach ($k in (Get-Content $regDosya -Raw -Encoding UTF8 | ConvertFrom-Json)) {
'~    $tur = if ($k.Tur) { $k.Tur } else { 'DWord' }
'~    if ($null -eq $k.Eski) { Remove-ItemProperty -Path $k.Yol -Name $k.Ad -ErrorAction SilentlyContinue }
'~    else { Set-ItemProperty -Path $k.Yol -Name $k.Ad -Value $k.Eski -Type $tur }
'~  }
'~  Remove-Item $regDosya
'~}
'~function Plan-Geri {
'~  if (Test-Path $planDosya) { powercfg /setactive (Get-Content $planDosya) | Out-Null; Remove-Item $planDosya }
'~}
'~
'~# Onceki oturum duzgun kapanmadiysa geri al
'~Plan-Geri
'~Reg-Geri
'~if (Test-Path $gammaDosya) { $null = [Api]::SetRamp([uint16[]](Get-Content $gammaDosya)); Remove-Item $gammaDosya }
'~
'~function Argb($kirmizi, $yesil, $mavi) { return [Drawing.Color]::FromArgb($kirmizi, $yesil, $mavi).ToArgb() }
'~
'~$Cfg = @{ Parlaklik = 0; Kontrast = 100; Doygunluk = 100; Ton = 0; Kirmizi = 100; Yesil = 100; Mavi = 100; Karanlik = 0; Gamma = 100; Ayrim = 0
'~  Sekil = 0; Boyut = 8; Kalinlik = 2; Bosluk = 0; Parilti = 8; Kenar = 0; Nokta = 0; Aci = 0; Opaklik = 100
'~  Renk = (Argb 0 210 255); PariltiRenk = (Argb 0 210 255); KaydirX = 0; KaydirY = 0
'~  BPlan = $true; BArka = $true; BOyun = $true; BKayit = $true; BKapat = $false; Dil = 'tr'; Tema = 'siyah'; BGorsel = $true; BBildirim = $true; BEkran = $true }
'~if (Test-Path $ayarDosya) {
'~  try {
'~    $kayit = Get-Content $ayarDosya -Raw -Encoding UTF8 | ConvertFrom-Json
'~    foreach ($p in $kayit.PSObject.Properties) { if ($Cfg.ContainsKey($p.Name)) { $Cfg[$p.Name] = $p.Value } }
'~  } catch { }
'~}
'~
'~$EN = @{
'~  "KEY almak için web sitesinden talep açabilirsin:" = "You can request a KEY from the website:"
'~  "KEY talep et" = "Request a KEY"
'~  "Web sitesi" = "Website"
'~  "gün kaldı" = "days left"
'~  "gün kaldı — yenilemek için kurucuya ulaş" = "days left — contact the founder to renew"
'~  "Güncelleme gerekli" = "Update required"
'~  "Yeni sürüm: {0}" = "New version: {0}"
'~  "Devam etmek için güncellemen gerekiyor." = "You need to update to continue."
'~  "Devam etmeden önce güncellemen gerekiyor." = "You need to update before you can continue."
'~  "İndiriliyor, lütfen bekle..." = "Downloading, please wait..."
'~  "İndiriliyor..." = "Downloading..."
'~  "GitHub profili" = "GitHub profile"
'~  "Discord profili" = "Discord profile"
'~  "Lisans" = "License"
'~  "Lisansı değiştir" = "Change license"
'~  "Cihaz kodunu kopyala" = "Copy device code"
'~  "Süresiz lisans. Aktif." = "Unlimited license. Active."
'~  "Lisansın {0} gün sonra bitiyor. Yenilemek için kurucuya ulaş." = "Your license expires in {0} day(s). Contact the founder to renew."
'~  "Lisans aktif. Kalan süre: {0} gün." = "License active. Days left: {0}."
'~  "Cihaz kodu: {0}" = "Device code: {0}"
'~  "Güncelleme" = "Update"
'~  "Sürüm: {0}" = "Version: {0}"
'~  "Şimdi kontrol et" = "Check now"
'~  "Güncelle ve yeniden başlat" = "Update and restart"
'~  "Güncelleme adresi ayarlanmamış." = "Update address not set."
'~  "Kontrol ediliyor..." = "Checking..."
'~  "Yeni sürüm var: {0}" = "New version available: {0}"
'~  "Yeni sürüm var: {0}. Sistem sekmesinden güncelleyebilirsin." = "New version available: {0}. You can update it from the System tab."
'~  "Güncel sürümü kullanıyorsun." = "You're using the latest version."
'~  "Kontrol edilemedi: {0}" = "Could not check: {0}"
'~  "AimPlus {0} sürümüne güncellenecek ve yeniden başlayacak. Devam edilsin mi?" = "AimPlus will update to {0} and restart. Continue?"
'~  "Dosya doğrulaması başarısız." = "File verification failed."
'~  "Güncellenemedi: {0}" = "Update failed: {0}"
'~  "Lisans girişi" = "License login"
'~  "Cihaz kodun (anahtar almak için kurucuya gönder):" = "Your device code (send it to the founder to get a key):"
'~  "Kopyala" = "Copy"
'~  "Lisans anahtarı:" = "License key:"
'~  "Lisansının süresi dolmuş." = "Your license has expired."
'~  "Giriş yap" = "Sign in"
'~  "Geçersiz anahtar ya da bu bilgisayara ait değil." = "Invalid key, or it belongs to another computer."
'~  "Ton" = "Hue"
'~  "Doku filtresi" = "Texture filtering"
'~  "Doku küçültme" = "Texture downscale"
'~  "Kenar yumuşatma" = "Anti-aliasing"
'~  "FPS Boost da açılsın" = "Also enable FPS Boost"
'~  "Senin ayarın" = "Your settings"
'~  "En yüksek FPS" = "Max FPS"
'~  "Yüksek FPS" = "High FPS"
'~  "Dengeli" = "Balanced"
'~  "Net görüntü" = "Sharp image"
'~  "GENİŞ GÖRÜNTÜ" = "STRETCHED VIEW"
'~  "Kodu kopyala" = "Copy code"
'~  "Kod yükle" = "Load code"
'~  "Öncekine dön" = "Previous"
'~  "Kod kopyalandı. Discord'a yapıştırabilirsin." = "Code copied. You can paste it in Discord."
'~  "Panoya erişilemedi, tekrar dene." = "Clipboard unavailable, try again."
'~  "Geçersiz kod. Önce AP1 ile başlayan kodu kopyala." = "Invalid code. Copy a code starting with AP1 first."
'~  "Crosshair yüklendi." = "Crosshair loaded."
'~  "Henüz kod yüklemedin." = "No code loaded yet."
'~  "Önceki crosshair geri geldi." = "Previous crosshair restored."
'~  "Sistem" = "System"
'~  "Donanım bilgisi ve geri alma" = "Hardware info and undo"
'~  "İşletim sistemi" = "Operating system"
'~  "İşlemci" = "Processor"
'~  "Ekran kartı" = "Graphics card"
'~  "Sürücü" = "Driver"
'~  "Bellek (RAM)" = "Memory (RAM)"
'~  "Ekran" = "Display"
'~  "Sistem diski" = "System drive"
'~  "Yenile" = "Refresh"
'~  "Bilgileri kopyala" = "Copy info"
'~  "Ekran ayarlarını aç" = "Open display settings"
'~  "{0} GB boş / {1} GB" = "{0} GB free / {1} GB"
'~  "Yenileme hızı desteklenenden düşük olabilir: ekran ayarlarını kontrol et." = "Refresh rate may be below what is supported: check display settings."
'~  "8 GB altı RAM oyunda takılmaya yol açabilir." = "Under 8 GB RAM may cause stutter."
'~  "Sistem diskinde boş alan az." = "Low space on the system drive."
'~  "Bilgi okunamadı: {0}" = "Could not read info: {0}"
'~  "Kopyalandı." = "Copied."
'~  "Her şeyi geri al" = "Undo everything"
'~  "Boost, grafik, renk, crosshair ve geniş ekran eski haline döner. Silinen geçici dosyalar ve kapatılan programlar geri gelmez." = "Restores boost, graphics, color, crosshair and stretched view. Deleted temp files and closed programs do not come back."
'~  "AimPlus değişiklikleri geri alınsın mı?" = "Undo AimPlus changes?"
'~  "Oyun açık: grafik ve çözünürlük geri alınamadı. Oyunu kapatıp tekrar bas." = "Game is running: graphics and resolution not restored. Close it and press again."
'~  "Geri alınamayanlar: {0}" = "Could not restore: {0}"
'~  "Geri alma tamamlandı." = "Undo complete."
'~  "AimPlus'ı aç" = "Open AimPlus"
'~  "Çıkış" = "Exit"
'~  "Arka planda çalışıyor. Açmak için simgeye çift tıkla." = "Running in the background. Double-click the icon to open."
'~  "PATATES MODUNU AÇ" = "ENABLE POTATO MODE"
'~  "Normale dön" = "Back to normal"
'~  "Gizlilik politikası" = "Privacy policy"
'~  "Reddet ve çık" = "Decline and exit"
'~  "Kabul ediyorum" = "I accept"
'~  "Eski geçici dosyaları temizle" = "Clean old temporary files"
'~  "2 günden eski TEMP dosyaları silinir. Kullanımdakilere dokunulmaz." = "TEMP files older than 2 days are deleted. Files in use are left alone."
'~  "2 günden eski geçici dosyalar kalıcı olarak silinecek. Devam edilsin mi?" = "Temporary files older than 2 days will be permanently deleted. Continue?"
'~  "Temizlendi: {0} MB" = "Cleaned: {0} MB"
'~  "Bağlantı testi ve güvenli ağ ayarları" = "Connection test and safe network settings"
'~  "Ping testini başlat" = "Start ping test"
'~  "Kayıp, ortalama ve dalgalanma (jitter) ölçülür. Sonuç oyun sunucusunun pingi değildir." = "Measures loss, average and jitter. This is not your game server ping."
'~  "DNS önbelleğini temizle" = "Flush DNS cache"
'~  "İnternet kullanan programları kapat" = "Close apps using the internet"
'~  "İndirme paylaşımı ayarı" = "Delivery Optimization settings"
'~  "Windows Update ayarı" = "Windows Update settings"
'~  "Kablo kullan, indirmeleri durdur. Yazılım mesafeden kaynaklanan pingi düşüremez." = "Use a cable and pause downloads. Software cannot reduce ping caused by distance."
'~  "DNS önbelleği temizlendi." = "DNS cache flushed."
'~  "Tarayıcılar, Teams, Spotify, Epic ve OneDrive kapatılacak. Kaydettin mi?" = "Browsers, Teams, Spotify, Epic and OneDrive will close. Saved your work?"
'~  "Kapatma isteği gönderildi." = "Close request sent."
'~  "Ölçülüyor: {0}" = "Measuring: {0}"
'~  "{0}:  {1} ms   jitter {2} ms   kayıp {3}/8" = "{0}:  {1} ms   jitter {2} ms   loss {3}/8"
'~  "Xbox kaydı kapalı, Oyun Modu açık" = "Xbox recording off, Game Mode on"
'~  "Güçlü ekran kartını kullan" = "Use the powerful GPU"
'~  "Saydamlık efektlerini kapat" = "Disable transparency effects"
'~  "Bildirimleri kapat" = "Turn off notifications"
'~  "Açık programları kapat (önce kaydet!)" = "Close open apps (save first!)"
'~  "Turuncu" = "Orange"
'~  "Profili aç" = "Open profile"
'~  "ID'yi kopyala" = "Copy ID"
'~  "Discord sunucusuna katıl" = "Join the Discord server"
'~  "Discord sunucusu" = "Discord server"
'~  "Tek tıkla performans ayarları" = "One-click performance tweaks"
'~  "Hazır kalite seviyeleri" = "Quality presets"
'~  "Oyun fotoğrafında canlı önizleme" = "Live preview on a game photo"
'~  "Gerçek boyutta önizleme" = "Actual-size preview"
'~  "Stretched çözünürlük" = "Stretched resolution"
'~  "Siyah" = "Black"
'~  "Beyaz" = "White"
'~  "Mor" = "Purple"
'~  "KURUCU  •  KİM YAPTI?" = "FOUNDER  •  WHO MADE IT?"
'~  "Tanımak için tıkla" = "Click to meet"
'~  "Kurucu adı" = "Founder name"
'~  "AimPlus'ı geliştiren kişi." = "The person behind AimPlus."
'~  "Bağlantıyı aç" = "Open link"
'~  "Kapat" = "Close"
'~  "Kurucu" = "Founder"
'~  "(önce eklenmeli)" = "(add first)"
'~  "Geniş" = "Stretch"
'~  "Geniş ekran" = "Stretched view"
'~  "Geniş görüntü AÇIK / KAPALI" = "Stretched view ON / OFF"
'~  "Görüntü monitörü doldurur, her şey yana doğru genişler." = "The image fills the monitor and everything gets wider."
'~  "Çözünürlük seç:" = "Pick a resolution:"
'~  "Kapalı. Normal görüntü." = "Off. Normal image."
'~  "Açık: {0}x{1}. Şimdi oyunu Steam'den başlat." = "On: {0}x{1}. Now start the game from Steam."
'~  "Açık: {0}x{1}. Oyun açık: oyun menüsünden aynı çözünürlüğü seç." = "On: {0}x{1}. Game is running: pick the same resolution in the game menu."
'~  "Bu çözünürlük ekranında tanımlı değil. Önce ekran kartı panelinden özel çözünürlük olarak ekle." = "This resolution is not defined on your display. Add it as a custom resolution in your graphics driver panel first."
'~  "Yanlarda siyah şerit görürsen ekran kartı ayarlarında ölçeklemeyi 'Tam ekran' ve 'GPU' yap (NVIDIA / AMD / Intel paneli)." = "If you see black bars, set scaling to 'Full screen' and 'GPU' in your graphics driver panel (NVIDIA / AMD / Intel)."
'~  "Boost" = "Boost"
'~  "Grafik" = "Graphics"
'~  "Renk" = "Colors"
'~  "Crosshair" = "Crosshair"
'~  "Oyun: ROB RUN" = "Game: ROB RUN"
'~  "Oyun aranıyor..." = "Looking for game..."
'~  "MAKSİMUM BOOST  •  KAPALI" = "MAXIMUM BOOST  •  OFF"
'~  "MAKSİMUM BOOST  •  AÇIK" = "MAXIMUM BOOST  •  ON"
'~  "Yüksek performans güç planı" = "High performance power plan"
'~  "Oyuna yüksek öncelik ver" = "Give the game high priority"
'~  "Arka plan programlarını kıs" = "Throttle background apps"
'~  "Xbox arka plan kaydını kapat, Windows Oyun Modunu aç" = "Disable Xbox background recording, enable Windows Game Mode"
'~  "Güçlü ekran kartını tercih et (oyun yeniden başlayınca)" = "Prefer the powerful GPU (after game restart)"
'~  "Windows saydamlık efektlerini kapat" = "Disable Windows transparency effects"
'~  "Oyun sırasında bildirimleri kapat" = "Turn off notifications while playing"
'~  "Tarayıcı ve diğer açık programları kapat (kaydedilmemiş işini kaydet!)" = "Close browsers and other apps (save your work first!)"
'~  "Sistem ölçülüyor..." = "Measuring system..."
'~  "Ping testi + DNS temizle" = "Ping test + flush DNS"
'~  "Ping, internet bağlantına bağlıdır. Kablo kullan ve indirmeleri durdur." = "Ping depends on your connection. Use a cable and pause downloads."
'~  "Boost açıkken oyunu yeniden başlatırsan Xbox kaydı ayarı da etkili olur." = "Restart the game with Boost on so the Xbox recording setting applies."
'~  "Tek tıkla oyunun grafik ayarlarını düşürür. Görüntü net kalır, dokular silinmez." = "Lowers game graphics in one click. The image stays sharp; textures are not removed."
'~  "Kapalı" = "Off"
'~  "Patates" = "Potato"
'~  "Düşük" = "Low"
'~  "Orta" = "Medium"
'~  "Yüksek" = "High"
'~  "Açık" = "On"
'~  "Uygula" = "Apply"
'~  "kendi" = "Your own settings.`n`nPress Apply to restore the graphics you had before."
'~  "Oyunu kapat, seviye seç, Uygula. İlk seferde kendi ayarların otomatik yedeklenir." = "Close the game, pick a level, press Apply. Your settings are backed up the first time."
'~  "Önce oyunu kapat." = "Close the game first."
'~  "Ayar dosyası bulunamadı. Oyunu bir kez açıp kapat." = "Settings file not found. Open and close the game once."
'~  "Panel henüz bir şey değiştirmedi." = "The panel has not changed anything yet."
'~  "{0} uygulandı. Şimdi oyunu Steam'den başlat." = "{0} applied. Now start the game from Steam."
'~  "Uygulanamadı: {0}" = "Could not apply: {0}"
'~  "Çözünürlük" = "Resolution"
'~  "Render ölçeği" = "Render scale"
'~  "Gölgeler" = "Shadows"
'~  "Detay mesafesi" = "Level of detail"
'~  "Çim" = "Grass"
'~  "Su" = "Water"
'~  "Ek ışıklar" = "Extra lights"
'~  "Ek ışık gölgesi" = "Extra light shadows"
'~  "Alan derinliği" = "Depth of field"
'~  "Yansımalar" = "Reflections"
'~  "Otomatik pozlama" = "Auto exposure"
'~  "Hareket bulanıklığı" = "Motion blur"
'~  "low" = "Low"
'~  "medium" = "Medium"
'~  "Oyunda uygula" = "Apply in game"
'~  "Şimdi önizle" = "Preview now"
'~  "Normal" = "Normal"
'~  "Canlı" = "Vivid"
'~  "Ultra Canlı" = "Ultra Vivid"
'~  "Görseldeki" = "Orange-Blue"
'~  "Neon" = "Neon"
'~  "Günbatımı" = "Sunset"
'~  "Buz" = "Ice"
'~  "Sinema" = "Cinema"
'~  "Gece Görüşü" = "Night Vision"
'~  "Siyah Beyaz" = "Black & White"
'~  "Parlaklık" = "Brightness"
'~  "Kontrast" = "Contrast"
'~  "Canlılık" = "Saturation"
'~  "Renk döndürme" = "Hue shift"
'~  "Kırmızı" = "Red"
'~  "Yeşil" = "Green"
'~  "Mavi" = "Blue"
'~  "Dark boost" = "Dark boost"
'~  "Gamma" = "Gamma"
'~  "Turuncu / mavi" = "Orange / blue"
'~  "Oyunda göster" = "Show in game"
'~  "Ekranda önizle" = "Preview on screen"
'~  "HAZIR CROSSHAIRLER" = "PRESET CROSSHAIRS"
'~  "Artı" = "Plus"
'~  "T" = "T"
'~  "X" = "X"
'~  "Daire" = "Circle"
'~  "Nokta" = "Dot"
'~  "Kare" = "Square"
'~  "Üçgen" = "Triangle"
'~  "Ok" = "Chevron"
'~  "Artı + Daire" = "Plus + Circle"
'~  "Boyut" = "Size"
'~  "Kalınlık" = "Thickness"
'~  "Merkez boşluğu" = "Center gap"
'~  "Orta nokta" = "Center dot"
'~  "Neon parıltı" = "Neon glow"
'~  "Siyah kenarlık" = "Black outline"
'~  "Döndür" = "Rotate"
'~  "Opaklık" = "Opacity"
'~  "Sağa / sola" = "Left / right"
'~  "Aşağı / yukarı" = "Down / up"
'~  "Şekil" = "Shape"
'~  "Palet" = "Palette"
'~  "Çizgi rengi" = "Line color"
'~  "Parıltı rengi" = "Glow color"
'~  "ROB RUN dış araçlara ban verebilir. Kullanmak senin riskin." = "ROB RUN may ban external tools. Use at your own risk."
'~  "Tarayıcılar, Teams, Spotify ve Epic kapatılacak. Devam edilsin mi?" = "Browsers, Teams, Spotify and Epic will be closed. Continue?"
'~  "DNS temizlendi. İnternet pingin: {0} ms, kayıp: {1}/4 (oyun sunucusu değil)." = "DNS flushed. Internet ping: {0} ms, loss: {1}/4 (not the game server)."
'~  "Ping ölçülemedi. İnternet bağlantını kontrol et." = "Could not measure ping. Check your connection."
'~  "● ROB RUN açık" = "● ROB RUN running"
'~  "○ Oyun kapalı.`nSteam'den başlat." = "○ Game not running.`nStart it from Steam."
'~  "RAM kullanımı: %{0}    •    Boş RAM: {1} GB" = "RAM usage: {0}%    •    Free RAM: {1} GB"
'~}
'~function Cevir($metin) {
'~  if ($Cfg.Dil -eq 'en' -and $metin -and $EN.ContainsKey([string]$metin)) { return $EN[[string]$metin] }
'~  return $metin
'~}
'~$St = @{ Genis = $null; Seviye = 'Kapalı'; Oyun = $null; Sayac = 0; Boost = $false; Degisen = @{}; Ramp = $null; GammaImza = ''; Matris = ''; Cizim = ''; Onizleme = ''; RenkImza = ''; Mag = [Api]::MagInitialize() }
'~$nisan = New-Object Nisan
'~
'~# ---------- Tema ve yardimcilar ----------
'~$Temalar = @{
'~  siyah = @{ zemin = (10,10,15); yan = (19,18,28); kart = (37,34,56); vurgu = (157,55,255); vurgu2 = (255,106,0); soluk = (164,160,188); koyu = (245,243,255); lacivert = (26,23,42); iz = (72,66,100) }
'~  beyaz = @{ zemin = (245,243,252); yan = (254,254,255); kart = (232,226,248); vurgu = (124,28,236); vurgu2 = (255,56,150); soluk = (98,90,122); koyu = (27,20,46); lacivert = (48,36,86); iz = (198,188,224) }
'~  mor = @{ zemin = (27,8,56); yan = (42,12,84); kart = (76,28,140); vurgu = (192,60,255); vurgu2 = (255,45,170); soluk = (204,178,244); koyu = (250,244,255); lacivert = (56,18,108); iz = (116,70,176) }
'~  turuncu = @{ zemin = (24,12,5); yan = (42,20,6); kart = (88,42,10); vurgu = (255,108,0); vurgu2 = (255,186,0); soluk = (232,190,156); koyu = (255,246,236); lacivert = (62,29,8); iz = (134,80,40) }
'~}
'~if (-not $Temalar.ContainsKey([string]$Cfg.Tema)) { $Cfg.Tema = 'siyah' }
'~function Renk-Yap($v) { return [Drawing.Color]::FromArgb($v[0], $v[1], $v[2]) }
'~foreach ($k in 'zemin','yan','kart','vurgu','soluk','koyu','lacivert') { Set-Variable -Name $k -Value (Renk-Yap $Temalar[$Cfg.Tema][$k]) }
'~[Tema]::Vurgu = $vurgu
'~[Tema]::Vurgu2 = Renk-Yap $Temalar[$Cfg.Tema].vurgu2
'~[Tema]::Iz = Renk-Yap $Temalar[$Cfg.Tema].iz
'~
'~$b64_logo_siyah = ''
'~$b64_logo_siyah += 'iVBORw0KGgoAAAANSUhEUgAAAbgAAABzCAYAAADqkhdwAAC6jUlEQVR42uy9d7xcV3X2/117n3Om3aouWW6yLdtyx73KphpsQ0KQICE4QGjJL5CQBEhC8ko3PYQkJJBCSQg1xqJjjDEGy8HGgAtukm3Jlm0Vq+vqtrkzc87e6/fHPmdmJKtcU4Lzvnf5M9Ytc2fOnDmz117PetbzCP/rQ2UZq8wSZstaduoqXu1AfzqPjMoqMGtYLWvZqdezzAuiTMd0TMd0TMdzPqL/lSktTzyrWMUqxK0C1/37t/P9vr7yzP6SkzlOzBGifqZRO2CJKqhPPBopXoy3Xq2fBBlzPht14napyZ6eSEd2TLBrWJA6XY8t+yQ9dAiU6YQ3HdMxHdMxneB+OtUUKogv'
'~$b64_logo_siyah += 'Es9b+Gp1bnTiaZE3F1tjzkTN0SLRQuPMIEp/lZJBDaIGAI+ieBQQEYwKgsGLx9Ei0zQrRbXRmczd/afy+GZgvVe3tmknHhg1Ox+VSXm6O+ldj9qQaJf56WQ3HdMxHdPx3Al5rh/gCtScArIcaSeVP+LRI8rGXppI8hKQCxQ5PtZKFBKhx4tD8YB6UbyCqnhUQ3rTNoQpGBEEQTGAildvjVgxKhhJMMSIQEsmcJpu95I94NR/J2XiO+uz7zy4it+b7E52obITP31pTcd0TMd0TCe4A8YyrrdLWNZOFu/kezNmmCNeBPIq0MtKVOZYEjJaOFrOoE5DqhJFjSCAoOH78GI1fAcCCirhZ4ig+V+KooqC4lUEATViMIgRNZElwSM0GU897hEnrVs1atz4'
'~$b64_logo_siyah += 'xMADt396+7UTRVIGmE500zEd0zEd0wkuD5XrwSyHNtz3R6x9XkWqv2qN/cWI0jGCJdVJgFaeuMQgxoR0lVdn7ZSWP2znxXq06KV13TdUceGOxSkJac6ggoj6UOMFeFSNCliIIislWkyQSXNtRuMbddn2ub/LXnRX/giynFVmFcvd9KU2HdMxHdPx/2iCW8b1tjsR/Jld92LU/ibIi8v0VVRaKL7l8YAYBVFVBMQEeDGUZDnvQ0PuQwRUJX+hAkUVJx6vnQJLRBCV/JQIIkr++CEVhspPO9WgYCTyRiKvihGi2GBomJFWSv1rLSY++FfZebcVp3kZn7PTiW46pmM6puP/oQS3AjUFG3EZ1yenmee9MiJ+C3BFgCCbGeAEjMGI3+eYhS6UMXyv5HVa'
'~$b64_logo_siyah += '1z3afyIIPk9W7NuPU8VgihyYV3tFIdmp9VQVRdRixEiEYPNUarziFMVaSrZlxryT1i2TZve//lXr4q8BLkCXKxliaBq6nI7pmI7p+L83wRVwZCCPrDSPvDqi9HuxlM81GDKdzDzqFWxIXEIbRcyhREHFiEFVcoAyJDhppyRpd+GKvhuiRb2Hx+PIisMhooSVCEtMRJInNR8qOSEnrgiGiOJZAiia4cjwtHCa4nDO400iNetwNO3o94Zl09/8Y+ulX4VARukmzUzHdEzHdEzH/yUJbhlqV+UL/J/y6Bkq0V8nUr4SBC9py4bjMh4NyauoxDRPMjmcKAFZBCSHEyX8rn3/vO4qaCbqUAUjhkgiLAlGLSqQ0iKVcVq+QZ0JxmUnmTSos4eGjuPFIe0z'
'~$b64_logo_siyah += 'ZihTpk8HSKSPRCoklClplbL2EmmMaESKz1IysZRjZ5rUZc+q7WbdH3+s9cvrVqBmZejpTY8WTMd0TMd0/G9PcIrKSpAhxK/gRwMiPX8oRL+ZSKXHabOlomLAdNJUQQoRFFM01gBtk/tp99hkHyCSAF7i1ePJsGJINCQiEcOEjrCTp9gmj7CZB9ip69nD49RlmIZMoraFNSbUaV4RLIY49PnUI0BETEQFS4TVmAoDDHIUM2QRC/2ZzONE7dc5WCl5px6hHE/YnbvH7Kb3vr/5/A+HZH/9dG9uOqZjOqbjf3OC617IV5hHlhuNV8RSXeK0lSHqvPpIAJN304zkyUW7W26B1yhFcdYGEcG2U5wg4vMuXERMhcgnZDLOdnmYjXIPj8sP2cKDjERbSGUc'
'~$b64_logo_siyah += 'h8d7EAcGgxEboEoTk5CEIXEVtZog2DZMKmKwxCJeUEKFJ2IRSkRS1rL2M6ALmcvxHKEnM1tOyHp0bqxg9pqNn388/vZvXzf5nqdzyNLz09IYm47pmI7pmI7/mQRX9Jz+gO8O9sjCfxCJfs2pB7RhBKsaePcmhx3bVZgUNH/JK7VQsRUQZAHuKcXvQlpLKFOiRouUp7iPR+yNrGM1W3mQlm+CgcgayraKJQYErx6nGc65dp4RETVi1GJBDUYjLLGgRo2E9GZ9LFasglGLVUOilhhLJIqTjJZk0sRqiUEWcoye44/Ti/w8TiulMrphp133W3/XuuobGiigTEOW0zEd0zEd/wsSXJDXWmWWs9wN8eilkSn9c6Sl01rSaHr1xmDycizQ8o2KSMEFwYQq'
'~$b64_logo_siyah += 'TToHqnTgQSumnficOjyORHsoSYk9sokHuYX7+BJbo3toxmNYDDYrgRc0nygwJiiZFFlTVVH1ea8v1IIGESMW0XCzYlWInMF6o1YscSRq81GFUEUatRiJQAWDSS3GC0YUMRiRqvYxW4/PTmJpaTbH+6av//2f6/nvBVorWGGmWZbTMR3TMR3P4QQX6P9ByWPIrP+tiOR9Vm0lpdUEIujMnBkJg20qglE6Q9qSE0xUuqqq8KURCbJcqpSkDzRik97Dveaz3C9fZ6/ZjDFQsX1Y4pzi70A8mcvaxBUR05kzKMboEPWoiTXeEWvlhkhKPzIab4mM3W1daVTETwKIkoiavlT9DFHTq7geMXYWahcZWGyIjhMxRxgMghBTIdZSaonVkZnUTPo+P19O05fG'
'~$b64_logo_siyah += 'M8yMr541eNZrl++cOz6d5KZjOqZjOp6jCa5Ibu/i9t4+O//9sVbe4jXNEPUetW1WZKh3MBqQOemS0ELbFMk2BFmII4PixVOhF0PCBv8j/lv+hYfsl2jZSWJiIk3ar1CMwRhBRBgfr6Ok+5yCcqmM5ISStowXisFMikabjZo9Yhi2mC1CtAHHxkhLj1MyT2yf2LDjIGfBnFH57vxWy5/kxV+AcI7V+Gyr8ZGRJOF1qLSaZpyWNvzRnFNeEB938zGzTvjloc1X7plOctMxHdMxHc+xBFf0297D3Uf1msHryvRe2NR6E1EbgMgQXsEg2Lx0CrqQeVIr9CELiDInmogBrxmJr1KRKk/I3XybD/KQ/TqpnaQsFYyPcZrl82u5QokJfx9HMeecey61WpnM'
'~$b64_logo_siyah += 'ZRhr2fDYBh5bv544TggzdaCiOWNTRAQT4FIfkrFYJB9dMJjdRuP1Rs1dSvTfJRP9cGvjiY0H44qcyZWzU+vPFzG/JMrVlmgWalBIM2m1qgzULNzuSqPL7qrfuA1WGKaT3HRMx3RMx88/wRXJ7b1sOLpizA0xyamO1qSqJkU1FiqyvFdFu26jXaqJ5KLIxSCAIir5HJqhQj9bdT23yYe4x36O1E5QkRqGCI8LUKQPOUG1U/mlrkVvTy/33n03i44/ThqNScrlin7wgx/iHe94Oz3VPrz3XfViUWXiOrRNyZkgIiBGkCgkPJNrschWEfsDq8mNVUrf3thcvyF/ZQbOtnBPu3Q8nRcdq5H9BePl1Uai82PKOM1agiSI/4FUuequsS/vDn/LdJKbjumY'
'~$b64_logo_siyah += 'jul4lmF+2sntT+PHT6sYe5MhPjWVRsOLT7Q9j9bRFzGIqHYLHBc9MO0MaatiVPCSUaaHRBJu5V/5Z/NSvp/8BzaCqvSjCplP8d7lya14vEKL0qPe45xjYrKO9x7viiTo8+qwEGrOs5u2JZutqBoRLEikECnYfHw8c+paTl3T41veuPlesl9wpvmRcSZ+MLt01PVzk+OvWcKSqEhuS1iSLGVp9ADfeuLB7KZ/iPyOSwV/pae1yohkoV9nz88m/afOnn91dQUrfiaV9nRMx3RMx//t8VMxPF3BrdFyJPuTaM35xkVftth5Ga2mQozmWVRoV22dge28cMuTWiA0dlRJNB/z7mU2W7iXL/KHPGq/S8WWqdEfkqZk7ccuZuNU2zR/MAb1HiMmn60TvPcH'
'~$b64_logo_siyah += 'BhGDlLKI7EfVFxFVT+DM5ElZRTTUnxb1Yf5byQT1qh4jfqaqW2aMW7aj1PrBPDluVSQ9162dvH8LwFKWRgC3cVuK45vAN8+Mrzoj9tEbFPOrZSovbeysf2CIobcsY5ldxarpYfDpmI7pmI7/yQpuGWqHuCL7Ix46L/G1rwoyz5E2g51MLmasBLp9sLbJJwM6osedUYCOFklGhqFERMK39J/4J7mG9dF3qZleRCMcGSq+S8EkQJGB2J/T/vM0ZsRgbYyNLNZajIhqngW970L/ZP8vi0cOiS+YC6joPkdeWBUoqiqKWhW1incq2vJkqZfsfCfp+1t+5M4F5cX/56jqSfNv47bsNm7LYJldxjILK8x96dfvv8t95Xcy03pBRuOWEqU3n5Vc/c5VrHIr'
'~$b64_logo_siyah += 'WGGmL9fpmI7pmI7/oQS3AjWrEPfHPHhyIpUvgpnjcU1VtZm6wL7XfPnXUGF5JHdkM6GjpWHA27ZnyARPRi8DOCb4T3kzX4n+AB83qNCH73IDQIvZNXLQszM0F9ghps3GjPLkFkUWYy1yENAvhypFhVDIiYjmSazo6YXH1Lyi83jx4ilGtUM69HhRcRbUCNrypA2VdKGjNdRy2fcXlE/8/YVcUIFVbhWrgCFghVnGMntf+vX778q+8pKM+v9n1L31edUXvmSIIT+d5KZjOqZjOv4HElwxCvAXrJtdMj2rYkmO8GRNpy5yOAnkEJW2n5oqHsGr4rWojqT9n8k1PBwpPTqDjXoXH5SX8VD0VaqmF9TicflAts8f07d7aLlOVl7F5cmtLYYSnlNVcV0E'
'~$b64_logo_siyah += 'lO5aTdVjjGnfipqwqCzD07TNdXIqSpeRjgR/Ai0UtyQArOHmjKqPPD5zmjZV0iNVsr915V13HpGc8DLAAR6GJECRKwzg785u/BdrspciOguW2SGGplVOpmM6pmM6phg/Zg8u1CoruDVyJv54ieopKRMNVOO8vMFoJ321xwCKv9bgEmBySWUTXNpQPFWdyXf5OF+O/wBnJ6lqDw4XLG6kK7O000xOFBGLFcFGEapKq9Wi0awDYG2EMZbMuWDAA+0+XTtliTAxMREGsuOYUpJgbfgb7xzS7g12FMS6XlBbVcWrYtvuBT6nPwbM1ABGsF5dBuqM2DO8NV+bXz7h3yIxf7Fp8tGnAVuMBixjmV3VXPUETZ6YvlSnYzqmYzp+5hVc8HEbQryVI/8loXxV'
'~$b64_logo_siyah += 'Q8ebDhe3BwA0zIvtT/6TbgGsdpfL5HLJSpU+viHvY1X8Dox1lOjFi++ygcvpjQWhRAQxFhtFoJ6JiQlGRoepT9Tp6a3KmWeeya/+6q/KnDmzJctSImOxkQ1JL6/Sin/Ve17+8mt42VUv46ijjiR1GXtHhxmfGCVzKcYYrC1g0Hxojy7Yki4H8OJnUrjOhdfn8eJw4sUZj4+cupZX5xT3my2f/mB++cRfyas5AJMTS4SfItt1OqZjOqZjuoI7SBQmpUNm/R8l0vPmltabKi4qZJKFvO+VV2baVfkUNBJDpwwKyc0QqeU68y5uTz5CVXpRr3jJKB5Xc4mTIpkYE5JNfbIOKHGUyBlnns7SpZdz+dLLWHLKEhYsWCA9PT2ceeaZbN26VawNfThATfiX'
'~$b64_logo_siyah += 'KIowxLRSx1ve8iauuupqduzYwaPr1vHd797OzTffzD133834+Bgg9PT0YURCNZiPMtDlFBfQV837g6igiBqceEw+tO4CzCqCNcE81TeNmIXgPrOwvPi84xrzfz8QUNozcNPQ5HRMx3RMx88ywS3LZ93+hIdfYikNZdpsoWoKmn4gjpgceuzyucn1Hts+bQRKoqIIMbGU+Ky8nbuST1OTvrYzQDE6oEpn6Dv/frIR4MfFi0/k6quu4uprruHcc8+hp6en/bTNZpOxsbF2dnDeFdBkexSgzbhUz/DwMM45ZgzO4NJLLuHSSy7h3e/6fdaufZgbv3Ejn7vuOu67736MsfT29uKdz90HOpBne0yhI4SCtif+Crtxj4rB50QcIzZS1VRxqib67cfLO449'
'~$b64_logo_siyah += 'vnre6x7b88NRpge9p2M6pmM6frYJLmgjinsv64+MxH4UVePFeRU1ooHNYXJ55DyH5JDkvpT7IHMl7QRWpsxn5R3cFX2aHunHqSPQUTp6IkBescH4xBgAl1xyCb/xG7/By172MgYGBgC01WwyNjYuIlAqldq3aqUaEpxzZGlWfC1FYlJ1OOeoVWtYazXzGc1GgzRNMSIsWXISp59+Gm9/+9v55jdv4l/+5d9YfetqvFdq1Vqb6KJd832dPl2uIh3ukLfqRNs9QMkhTIlySbCsYSR+eTpZ//qxtVNf9cTEQ9sBSwe6nI6fcigIK57FMP3KAExMn7npmI7/OxKcnMIpsozrbST64ZjykZlMNlGNpIu5WKzlUhRv+dfateoX5AvUUJFePifv5PvRJ6mZ'
'~$b64_logo_siyah += 'vpwlqQXC16b9x0lCq9Wk0ahz3nnn8+53/T5XX3MNpVIJgHq9TpZlRFFEb29P+2cbnniCdY+uY+/wCHEUxJezzLWruZDowvB2uVTi1ltXM3/BAo455hjmzZtHqVym1WhSn6gTxRGVUplX/uIrueaqq/n6jTfyvve9nzvvvIMkKpOUyjiftfuEWlSfebILEmIhXXv14WxJ7lUuBkcWRiYwsVfXFJFL1JtvnFA545r1k/dvgWWW6WHvn35yW4GRITxDzyJhDU2ft+mYjv8NMaVdayHD9Sfmkd+p0v8PLert5Ja7oEnBMgydt2L+rKPsWPxGcnPRXubwVfkTbonfT1V6gmaJ6Wyp8xSBtZbxiQmOPvoo3vOed/GGN76RcqnEZL1O5hxJnFAqh0Q3MrKX'
'~$b64_logo_siyah += '73znVm655dv84Ac/4PHHH2d8dEJ6azUUxcaW//7v77LkpBMZHR+jr7+fD3zgA7zrd39f58yezfDevSDC/PnzOP2sM3nxi17EC55/BYuPPwGsJW218Br6f3Ec02w2+djH/p0//7O/YNv2p6lUerrnD9oJujgfnSo2/78IFgtisDkxxxJjNMKoySLiEiIPxYn+wmOjax7nfzdcebhr7X+8IsplSvWBX+kfPLanvhASRNSkzdQW90mJUU19ZJMsjiRTaTnvKtngx0amma3/722HZMWKZyebt3IInTYxfg4nuGLe7Y9Zc0pJqt9DtAZOVUVsIfbY1SsLD2rbKwgSZt+KgWvF0cNMVvMhvhz/ERWptZ26NVcjQcFaQ+Yyms0Gr1n+y/zt372PhQsX4pwj'
'~$b64_logo_siyah += 'TTNUPZVKBYA1Dz3IF774Jb7whc/zwAMPto+9nJQpJSWsMahXSpWE1f/935x40olMjI1R6+3lH/7+73n3772L2bNm0UpTMueoT9ZJXYAy58yezVUvexlvedvbuOCCCwBoFYlOhCRJ2PDEBt7x9nfw9a9/nUq5hrEW9flrKdZtlbaRKvmIRIB1jYqG2TtRI4JRIxbjLbGPs8gkJWPk8YqJrlkz/qOH+b+yJ9epdveXcftZV2673tCzpC+qf15UF6HiUKxXtV1LUkHyyUCaGKk2Kf9d73/U/1hXaKj+poMVK/R/jOm7Mr9N5fchwXS2ldMxneD221arEdCV8vhXytJzTYux1KjYtv5j4ErSpb6f1yymneMKBqQTR00HuZcv81/JGynbCupzzclcjLmo'
'~$b64_logo_siyah += '2hqNBuVyib/4i7/gne/8nXZiAUiSADeuvm01//LP/8w3b7qZ0bFRSlFCUgq/C8bc+7I3a7Uqt93+XRafuJjJep1Ktcrfvu99vOc972HWwCBpmuI1/JXJq68sy2g2m/T39vGya67i/3vHb3H++RfgvWdifAIRqFarKMpf/Plf8md/9ueUyhXiKCbLMtT7QuorJL221LS0tTGNhDpYNR94x2AwWE000jiLJSlZMQ/HUevSR8Ye2ZO/b/8rFlZVNatXrzZPrl4dPTA6Kn0TE8L8+bB1K6O1mrJ5M9m8Mb9t20Yd3FDRF77nPX7ZsmUqIj+z11f03FY/eXRygd28uhy7811KCtic/drlRagFL8hHkdiW2vWTY/Mu7F+1eTj/AE0vnP8L4vplatcsQYeG'
'~$b64_logo_siyah += 'fvzr6psv0toWZUEJ8BaT5ctLAmQeMRHiFIkcxpuWEUlsps36628uPTpdxf184pA9uGWoFcT9MeteZalc02Q8FcUWrPhgIKOdsbCuKk7pEETCrJujQpVtPMpXondLEiUYH6k3+aiXF3AeExkmJyc45uhj+OQnP8Wll13CZH0yyG3FEVEU8cgjj/BXf/nXfP7zn2dysk6tWmOgbyCopLisS2akrTOCd57UJcWYAMWYgMn7gt45UJ970tF2+S4lCdVKFe89n/3sf/Hlr3yNV79mOe9697tYvHgxExMTNJpNrDH8nxX/R049/TTe8pa3aX1ikjiKaGXpfour0JlXzzGy/ChDtZv74gFOUxGjkVFpRlROFl/76Ap41RDLBFYJz+HFVVXNRz7yEfuOX/3V'
'~$b64_logo_siyah += 'ymVXveiYxS+4fNFppWpNxIuqseBisGKMekQy46XpXXNk59M7Nv1/y5c/effdH26ec85b05/JwS3DyBCu8ZatbymJOz9r0gzWhPgCVZbQEFURwXsVMTisRE3KHxhYtXmPLsPKqmniD8DdZ2u8ZjaniiEhSy3EqMHYbiJOFlYbUSQDxOPF4NWgziMRYDQkCAAraAYYh6rBxBG4/PdR/nDWhf2xFbT4O2MRUcR5vLGMqTJc38n25askLSrNZwsbXr9M7fJV4rYL7ylZft/DpEIcSafEFxMe0AriI4yQ+MhQwZc+I8i1xWNMXy3PmQpOZQXIKHeWemX29yNJToM0E1UrUlRnmpuAhn2szx8x+KNpLq8suQWOAZQPyy+xMfqhVE0/Kk5p0/TD9Vavj3Pa'
'~$b64_logo_siyah += 'qafzhc9/nhNOPIGx8XGMCLVajWazyT/8/T/w/vd/gN17djNjcAAj0ErTnK4fYMNcl6szgC3gsoxaTw/f/PYtHHfc8TQbDWo9PXzwHz/An7z3j5nR24tzrk0OKaDXgvHvcrZI5h2TkxPMmTOHP/vTP+ctb30zWZYVDgVSShLuvPP7+spffBU7d+4gTmKcc0ECTIopQBNm4vKhd9MB6kCDYU4rM1StxUpMQkkjSlnZ1EqJce+7b+yu9zyXSSd33313/LXPfKZ36ZVXnnDqaae9rtLTc2UURQtsFEXFZaPqLaoiIirGeMCrastl2c69O3d+ZfUNN3xsZl/fky+59tqJnzY0yRBaf2tlQTlr3m3Ez3Y+H8bcD1EOl4Ggqt4IcVNKj06Uzzhv5j/9cKw9'
'~$b64_logo_siyah += 'nvn/OCw5NCT+sy/RUzL4rkA1/6AXU0Gaf7RVOoVxURoDuWpf1zok3fOkXedXAgFb2o5a7V1IPkW034KWb6+bqowDm0W4Qz2fu/Zm+V73sU/xqpFbl2I3l7kztpzTdLhghLzv+98WR8q37KWIuJHxW9d+U/55OsH9fMIcfJO7ygwhvtfMfFNJqqd7shTUGkxRHHU5uRXzbZo7XxeLdbjSvTgiTfgSK3hSfkisPaQ+wIEigjWWSqVCvT7OhRdcyDe+8XWOXnQ0IyMjqPfUajXuu+9+XvDCF/KHf/SHTEyMM9DfR5alAbZUHyqu/HI3IliB2BqS/FaOE1yzyatf+UouPf98Xvb85/PCCy/gU//2r8ytVYnUExmwEqq6SERt94WrinMOAXprfQzv2ctb'
'~$b64_logo_siyah += '3/YW3vKmt9FoNkiSBCNCq9Xiwgsv4ItfXMXMmYM0GvXcwcC0k5yRoiWgeHXB9ie/tbyjp9TirHmTjKQQG4s1FiMaOZ+2vE/efW7/Bb8Yktsy+1y7oB566KHku9/91hHLfv3Nr7/wkks+N3v+/P+vp7f3uHKlUrJxbGIb2ySyJo5ijeOyi6LY5wP4JoqiSqlUOnb+0Uf/zuWvuOa9m7Y+uXDdjTeWpgqnTynWhi1X2bX+woif5zIc5G8Jss+z+HxjowjeGJ8mtT+c9cEfjrKy0zL8fzlOWRvOVgqXxpbBAofQDsBDPsJa6KmbAqDQQLC2eeWcM9OC5rp2+GimuHU8O/LH7lSHhdxsoeLeToCqlEWYG1nOLlnegfDfn75SP/GfV+kRQ0PiV3D4vmHo'
'~$b64_logo_siyah += 'LYpurrAYWNIKyU2lrR/bdZO2lrxXMM2Muhe+C7Bm1fT18pxJcIrK9Szzv89D8yKSd6tkYdJNiyvLoCo59Bi+dniMxlS0isHnPSZBxdHLIPebr/ND+U+Cc3Wqql5VFa9KFMUMD49w+eWX87WvfZX58+cxWa9jBPr6+vjCF77I859/BXfcfju1ag9iQj8ucy6IJ6tijGDb2paKNUJsoGQNZWOoRIaSNezdto2nn3icLY+vZ+tj62nuHaYSWxIDiRESC7G0hxtU9pNlLvzkyqUyg/0z+ei/f5SXvuRlPPXUU8RxrN47HRsd5cILLuQLn/8CM2fORL0nKZUwJsJY097Weu/w3uN8SHJOPZFxbBkTju1PeeOScYabhthGYjCCOOO886mLP3Tp4KVHwirP'
'~$b64_logo_siyah += 'c0jGS1WTO7797SNf+IKr3nbiiSf8bblaPTpLszRLM+ecU3VenDpxYe49twdUQVW896Leq6q2nHPprLnzfum0iy+94ta1P+jt2h3/ZMeXw4r1N5dfJ7hfcxlNLRhR0tn3a743z8EFF8XEGdGn+/55z5d0GXaaWJJvgleF82Dghe2Er+3088zbwXYqB0hOh3yc/KZdt64qqi0rlFd4WebIGhktgHLEtZHntk9dqUuGEH84ckyRxBUuSSKqgNv/udvH0DkujQxWhXuqvaxRVIaQ6WvmuZLgVoERRHtN9U0l7Vno1aVWTBhELuo1MW0x5QxHmX4m4wnuj79FbMqIRIgYKtpHXXfwDTtEFJvceDRcj847UGVkdC/nn38uX/rSl5g5axaZ88RRTG9fPx/6'
'~$b64_logo_siyah += '0IdYvnwZo6Oj1Ko9eULLcQ8fiBteC983sHmFFIUqjAjyRCeUI0OtXKKnUqZaKVGuJMSxxYoSC5RFKBkhMRDlTgTSxkwKgojms2xKK0uZMTDIHXfcwQuueAH33nMP5XIF9Z6xsREuuewSrrvuc1QqVawJMmFB5SRUa5pv/JQuOFWFWmK5/pEefuXEFm8/azfbGg4xildvvDrnnSyYaLm/Dx/gFc+FxCaqKp/+9EdmLlpy4ouPO+743xYxkrksE4PtCHhq9yYK1KFQANmFBbtFlThOkr6BmadN7q0Pqqox5idr0usKDKvww2/tPybW9K+8x3WA6A4i0SYmBT05FaM2U7NrsjK4QkFYMr0TLzbBgujHX6EDCGdnQbfBHuaP2ompO1F1f9QOdyvgykP9'
'~$b64_logo_siyah += 'vv1x1bADF/IlAaTeolk2HKfw8euXaWXlUM6AO1gSX9JW37tCntnfecbz5j9XG8xMblu+StyqZdNass+hBKeyHPwf8MAg8MZUJn3g+dlcQFk79ja5C0CVQZ6wd/Ov+grqspNIa2HPo5aEHm6yH2C8tJmy6SHInUhbYLnVajB71iw+/elPMTAwQJqmgFCt1fjHD/wTb3/720mSEuVSBe87kl3ovnh7AZdagciY4CxghMgIsQRr8QQlwVNGKYlivEe8x6oS54ktyT8JVuj6dHgtoMVCn8V7Ba80m036+vrY8MQTXHX1Ndx374/oGxggKZVoNBq88IUv4P1/97eMjI60/65t8bP/XlZDTy6JDMQV3nf3IH95xShvPOFptky28DRxPrWZb6bOm1dd1Hf+'
'~$b64_logo_siyah += 'K2HIL/s5QpWFA/rq1atr6Zg7/nlnPO8dlWqlrOqdsZEJVrf7krS7GygFFGhFOjTcfKayVKocWe3pnxl6Oj9hXlkbZAeqrv53kbgjVEkh32t1pd+2Ao0RsHibiE2j6t8M/uP2J3NyyvROHCiUX0wzPQM40mmobJ7NQxwoOUzlb6bymAe7nwjxZEarZDivMcbVguj1B01AKjIk/kNLtQd4XhaEGsxBklr395I61Ht+MH2hPMcS3PUhBWlC9KqY8rGeLFPUaG4JY4kwhERnsPQxyA/Np/iYeyUNt4tTsiuZ0N2k1ImlzEP2G9xX+hw1OwMxtEWSi9Utcxn/+IF/YNGiY2m1WqgqSRLz2c9+lt//vXfR3ztIZBO83xcmLKqeYjyh4IWEHprHiGJRjGhe'
'~$b64_logo_siyah += 'wUHVQl8s9MVCb2ypREJJPCVRyqIkokQoEV4ikDj/PiQ30aLyCF1tDcSS3JqnWq2xfds2fuEXfpH169dTKpcxxtBstvj1X38jr7v2tYyM7MZ7R5a5fE4uH6gwtnNeAOeV/pLjtp0JN63t5x9e1OBlC7eyqdEkkzqZb4r3TltZ8pfLFp3dvypAlfLzuIAC2qrR6m+sHlj6ghf98ozZs0/KsiwTweB9ZxOS5y9pC2bnSS3/HVb2MXYXEUrl0kJJ7Ow1q1dX2v2cnwCanPyNwTck4l6ZORooVgkshzbToagjLUQGF0UkGcn3K7Ne+aGiApxeMkKsXJ3XuMQXlCxWDiIlN5Vq6+dx2RqDAi8+dP8tHGO1zGKEY9tkpEN/IBQhVmVXAvdP99+eYwluGfil'
'~$b64_logo_siyah += '3BoZY9+IaugG06GvW4kQhIQqiUR82fwBXzDvpGUmOMVcST+DNGQCh2eYLdwgK3Cm1fZhszYs5lEUkaYt3vymN7P8Na+mPjFGlmUkScJtt/03b3vrb9Hb0xOuRO3gGF1gVrtvUrgVGDouBrYNVwqRQMlALQoJbjBWyvVRkvFxeozSY4WyUWLRduVmxRNJEFfJ0ap2aivGD9qgmxi89/T29LFpyxZe99prGdk7gs2dw5vNJn/zN3/NscccS7M5iZiiUAlc6m65MwCnjixr0qLB39ytNIZbfOSiUZbO3cuOzGHFGVTTyFdOHBmZ+eawhi/7ucAgIsIHPvCBnpe+4sXnHHns0b/ivfeSZ4qg8+nbd1RUTO6Vnlu8i5VArHMuB73C5kdUlVKlMqtncGDm'
'~$b64_logo_siyah += '8MTTMT9mI05BzCrc3j84Z5HJJv7aOZ+phre0y3e389BSsGbVeCRNe2a8S4Y+0YBp1uQ+cXk72V+kP2a19XNDHQTxAcI8ObAbD7xxKfpv1nB2Yok1TCcc+vOgaBzgrYdfcyFbQv9t+rp5TiS4ZVxvBdFL7OzLrFbOzaSZKWrzkbB8TstRpReRjM+a3+K2+F8pmT5ELEvkigDrqaNGje/zCTZxPyZLyHyK5jY3pVKZVppy4okn8Zd/8RdMjI+Tpp4kMjy2/jF+9VevJU1bGCthri3HFooJMlHyXl6ezCioWWHsXHKYMTJKyUAsiqjHolSMpz8xvPtv/54/eN/fMDOCHuNIctkxK8EjzhZJJwdUTd4gQlVzC7l2ki3o5F6VGYOD/OCuu3jHb78Tay1p'
'~$b64_logo_siyah += 'q0lzcpI5s+fwt3/7fow1RNYGmx5TJLXCmTwIL3t1tFyLxE/w3R11vvm40A987IIRTp7RoqFlrZpYRK13reQdrzvpBTN/XlXcTTfdVJs/a9aiU08//V1xHPfnKtJG8grNiglCbnkGcUUvUxWXH63Je3jq271I8d77crk8s693cP7w7qz3J4HSVCyl0Y1/kZjWHK+0pNghmdywL+8OBd92UVRTm0iU2eq/Vv9m2+3TxJL9Nw0qQ0PiP/kinSPK2WkAJ80BNhdFa/M5FaIEREgZaOylXCii73+/NXn/zSiXdr+mw2yo1IZHukOGxIf+2/SQ93MiwS1hmQJYH78hkbI1GB9gHI9q+LesVeqyk0/wZh6NvkUv88hIGZRjWaQX4EipMYMJnuZO/TjGWxrZ'
'~$b64_logo_siyah += 'ZBAizvGnyBoia3jf3/wNs+bMptVqERkldcqb3vRmNm9+inIpIW2lbRmvfbwJpONMYPIEY0Rz5manhxYDsUCU999KBmhMcszxS7j6be/kF97+bk5cfBJRq0Gc9+qsBmjTCrkrea61SbEm5mmv0y5q85RVlcnJBr09PXzykx/nox/5KLWeXhRldGSEX3rVK1m27NU0JluUkhLFPGExfuVFc1UXh1OH8ynOO/7jSZjM4Ig++MwLdzCvZvF+wFhMhisfuXdH+a0/jypOH9Jk7X33Lbx46dK313p6LvLep9aKyXFLcV4l15cOmwftDLiTk5QKgpDkbhGStz4AnyRJtdbbt8hn9Z7rr1dbWBxNNa7PE9Pouxa+smxGX+OcemOoGquJjTSOY42jiDiKwp7D'
'~$b64_logo_siyah += 'SEClbSTlVEtPNuee+eeKGq6fTm7d0SZNCBdZwxEK2bPpv+WJr5jCKFBiT4A5n3HTLip+1339T5o8RWi51oGh1SKJf+YqHVTl4jRsH81h4HpBMC2HN8p3pq+U51CCK6isv8ttRxriF7doaPH7MAHrJKbMqN3Gv8uv81R8Bwlh8cYoR/vnMdMfDWrpYzb/LZ9k3OwkklKoTLxHvcMaYWRklKuvvoaXv+LlNJtNImup9Q3wgQ/8I7f992pq1Z5c7zGMAEgBCXZdRVYEY/KxaSmGaQLuEJFXcAJWPIkRarEwkAjl1LP0Fb8UqgnvOeOCi+lx0BNDyQTySRQqtjxx0k6ilqLDLO3FuHs4x/vwOrMsxVrLe//4vax7dB2Vag1rg2jMe9/7h8yYMQPNRZtp'
'~$b64_logo_siyah += '0218kPVSj8sH1b0arIXbdzi2pkIWxZywAP70sqdIFSKNjfNeG03zxrecfXZ/lwP4z3gHj6iq/PONfzvj0qVXvHTevHmv9t6nJrygkP67nNIL/M9Jp89lutYKR64co2E6o+ivxnFC7+DgvPHJsWTZsmeXZBRk2Sr8zo+9sVcak6/wXta5pPqYq9Qec5Xa+qxcWZ+WKo+l5epjWVJ5zMXlx1IbP+Zs9IgzpfVZ1POevvfevpMV+/BhDrG2dZkdHv4+P9VbwWLVYvzi4LefcinE823nEj5cQgt7G8ELSGKJYktcskTFLbbEB7rl941iS5Tkt9gSSQBvfpzNRzEJsucNt9HMTax0/8o/rBGcZYRjvB4+iefVW+SVzbFyL3RGKabj5xNtqa5VIVe4qpnx'
'~$b64_logo_siyah += 'kpKW52Q0Wz6vtkW8lKjQtHu5Tn6HnfIgsVZoaJ3IJgjCAk4EDLH2sNU+yl32OkqmDD5Q6jXnZTdbTeJSzLv/4N3tg6j19rJmzRr+6q//miiK2sof7cVOhO41RnI6vcl7WVYEixIRqjAjmk+NBp24svH0WRiUFr3zBzj/6l8kbaXEScziM85mEGhFCpmCF7yGic1IwOXTm85oICO0+33SGXjXdpYL823qiGzMzp07+eu/+hv+4z//HXIyyqmnnsovv3Y5//avH6Wvt5fMdfQqi/GDHIhFxFCOY4bTiDUTGYsWCPV6zAsX7+KXn3qU/7p/icwoNzJ1peP2PDXvpcB1S1lqczfwn13bDfTLX/lK77wjjjp18ZIT326jqOK9T71zuWOSiDFhi20knD9f'
'~$b64_logo_siyah += 'GN6KwSg4XEeuoq3SLftpmkKt1juziZR48skS0OgqeA+XcRTgCXtkuvOEN/5uNLfXVMd3l20ltvWWJOWoZVqZE7xTb9RHapzXlotSlzWzqHXvb/zrbv0HEZEpLVD6U7rPj/mGyE+Wpp7VsaksXyXu+mWaNMe40OkzkaBD9L7UQKTCROp5QKEhui+MmSvXma6jE/VE5Moh2vltDVgcGXoyj5cf4yIW2ACiq5apZT/ZtVV5/008lyURppmFPeWh+ooCPjbYzPPd5TfLniDGLV5RWfk/6EJwwOcb2id5PyN+Eo3OQx5H0H39ucTQENpOcGvyi6yk1ReZYt5L826FGpyp80X5I7bzIGUdYJzdZGQYH2qdOXo8DSaIpcR/y78zYXZRkX4yWm0oyqhnYrLO'
'~$b64_logo_siyah += 'K17+Cs4791zSNEVMUPj406E/ZWx0hGq51vZqK6j/QR0lZ3zovh/oQvsnyge7i5m2SELvLUIpi2dGYhlotLjwmlcx+9jjqe/di2qVo884h2Nm9rHdTdKKLKl6UjE4D1me4JyAuPy5Me1PoJMOeq9Ke5atWDMqpSrXf34Vv/Gbb+Pc886l2WwC8OY3v4lPfeozNFvNtn8cCk7DgLx2DfxENka95bt7Jrgm8phWhhtXees5T+kPNs6Wp0dnMpDEpM3oNQjX3aaXe7jtZ1rArVu3rvT1L123YNlrXv+W3t6+RVmatUSItJ3+8h6HtTjvQzXnfbgGIGy689NkRXA5y8PmeFShZJpvfmZaotK2kZEfaxTi2DcMNVasWNF6fU8r2fzU9mYUU5NSSTWJosSl'
'~$b64_logo_siyah += 'Wp9IdTJK1WQ4m4nzLZfu3b1hYvbKy0X284gTEe6669/ir/3eZ9s/X3DiuCw+/erSpMPYwR73vcdvCG8yl+f3WA1czjHHENVaC0o9R1Z1fLwkAPHERPtCTmst7WlWdTd7aDZrWpqYkN5aTXfNgtJYuH+9XpfBwUEY7hxTnMSSZqmJkknJWhVN01RbzZZGsyLfbPYqu3cB0Kj16c6dw57VT7eu+ZVrpHxxWU455ZTs2Ypar1iBDA2hzTGOVzjJOTz77j8Ptvpr3jIfEeEXf/VGufXZLpYdVwCVD599T1SdffYJTvlobLgw80Ge8tk8psOtOdjv2pWXcHGOhZrDH2NbmveWfZIkos/Kb5CfzHLwsM/3M/QzXLFCzSlrkTVLUAlJU3+e/olR5+IR/06+'
'~$b64_logo_siyah += 'N0PhXEeKqDGFOF/JlLjB/B1P6Z2U6aMuo2QEc8/Ut7Aa08tsHCm7ZBP3mi9Qkhrqfd5nChWK92EBf/0b3hAuMOcol8v88K67+PoN36C31o/3LqjrK4gpCAnhKE2uZ9nJb7ksVwFTihIZSAyUCLT/RDwVUaqa0m+Ec3/xV0LVF1lwGYMnLGbxklMYv/dOxiuWmiqp8zgMTgTnldSHoXFnNMy/5Z8zoxrwFtqG3QGozyHMJCkxMT7BBz/4QT75qU8iQLPR4LTTTucFL7iCL3zhi7kjuLb7k8/YmYsQR5a7d8c4lyFWcPWM/iiT3zrrEf5o9WUGjOKiy955/FVH/MP6oS3BfX3oZwGNiKrygQ+srCx9wTVXz5k39xddlmXGGKvqc9nRoG3jNJS4IoLx'
'~$b64_logo_siyah += 'BbkERb20B6Y0zFHSYTGF6lwECXAblUq1vzYwWHuiXv+xX89rZ+yJn9w+OWvOWc8/qeGasxTbI2Dr6jO8a1W985hYxSY+jpPGTOP3TDy1/oknPn75zmPfMNQAuPXWW6PJ1R+rjtyxfvar/ug35mUaJYpEWipZNdhqS8Rao1cddbp3WYbaRBNj1ckl4n14IxVrjXjTW/XGtVKxc2aoTzMjEomJjRpj/Aw9Wp1zSBSJT72ZadQwED6IxhhVVTXzY++cC7svS+S9rxiIMvXeqk0dLrM2yTRT1aNmBhDEeK+LF6TueSc11u3cPPrUx57e88d3/OvIW65eMfnhr61siciUqv4uZY8LE0NPy9FCp5BYFF+KiCYzbvm1b8qtQQsSPVBpKwe47PatZkTfcrU6'
'~$b64_logo_siyah += 'GZK1n3ix/hURXyvIzVNkbtoguWXvgw6ZpFPgqBHEf+yFEws8nJ4WNid6aHhSwDYddRF+2P24n7laZ3k4ihTUEwcvFpwYUi+BmRkcCEISTQQ7nrLjjTfLJg4Enx6qRkb0P16sR5YjFrQyMgypGNLU4SsRvhjIjy2GFjhBvUElZeO135IfW/f1+mVql63CS1cl+KGl2jOzzKxU6bd5rskMXjzem5zAk08SqcEYRazBqMOkQAxOI1yaQpT/vnhsL20CkGQWMUqkPpw/p0g5RhsTrI0AlrPKAK7Hzjg/0vhoILNEIuqkJoPcx9d41H+bfp3LXrudlqkHOQIxZJpS0UESKWOw3MsXGZUtVP1ASIISGI+xiZioj3H6aWfwguc/n7TVaiua/NMH/hHfaFDt'
'~$b64_logo_siyah += '7yVNPa6tkVLIERSQguZsyraXQQDic1jSSiCVlAQSUaqilFFqAq3xjNknncy8sy+i1ZjAJgkoRKUSx1x4EU/88E4aFjJRWhZaOWIZaagEvYSvkbBYF7VabqkQ/mnT/3MVWO/p6+3h6zd8nft+dB9nnnUm9XodgGt/7df44he/SJpleaI2nTmsLisdRShbWDcSsXnMcXS/kAL1ccPSBbu58tiNcsuGM7JqVQd3jVYvAT63lrU/iz6cAHrnnXdWFs47ackJixf/ZpwkUT7zJu35NpGA9Wi7cSqIV2OMERHxPkjPKIgVaYtYhx11YFBKLgyn3pOUk97evp6+scce+7EINHrrrdF/3fzhgZf85l/+We/sua9BxKuXGDRv7XoPXsXk2s9IZoyYydG9H7tl'
'~$b64_logo_siyah += '5duG9FbNYDU3PbJ64UlXveVV80487dU2KR+twfBXAGOsxYeEnLv+FXxbbYvgiJh2q0rCCEVBTZJ9UAnJHya/1qQ4HR2Y09Pe8qkARr3aNsVYURHxYsJCo0HQOjxfQBnSVisdTV+RbV22e+zRJ9du+dZvvuTPb/vk731yz7V/f+3E4eqMdjJQLjXyrC4eyUeNvl7s8snlq36ci3VlXi3InexJXWc+TTvTH3KQA/FGiJzncd8Ic2pD+1U7pyxDWAWxrV4QG+ZkLogCdD/+/s8hoJFFUseahZOs694M+JT3RIZ3ZkIDQ9wWZfao5BeFAzRI3brMUImFPwT+9vplmOVTdK0oqutY+CuBX7GGOuFxNQH1WXgRKojziJecw+BoqXAFcP+zE6EOSTUcYxCS'
'~$b64_logo_siyah += '/uSL9QxjeL5XLhU4KYV5CCWXV9cm77Qb3ecktqXaslADiSkczzxqcwEt3y2olyc4H64i6RLy9pFBMs92W+L5EcAylrEKsMSXRVSMo5EJRBXpZZd5gtv8f1CiRksmaZqJ/IMa9Ey8ZPT5BVR1DnUZ4SG5kYgYrw7EB18za4njmPH6GMtfvZzevl5GR0fp6+vjwQcf4js3fZOB3gBNRgJ5+61N+S8sbIrPeFvIsJhZy7eQVoSSJTAmRakZ6AFmWqXSVM585WuJ+gZpjo9CKW5fnfMveQHz/+3vaYoyaWDCK4mBlsuVUSTAkS6fgJM8yeUKHGFNM7nKKh3RXiFoZO4a3s3HP/6f/ONZH8AaQ5alLF16GSecsJh16x6llJRDI8OY9jhEniLx3hPZjB0N'
'~$b64_logo_siyah += 'eGiH4+ieFlnudZdmwi+fupY7txytrXQW5dS8EPjczwqa1IceSt7/pS/Nee3rX//bPb29i5xzmRFjjGqoxGR/RVxQVY+1dmxkZMvatQ//6KznnfmiKIoTFPVoZ7pbpFPJha+NqvpSnFR6BgZn7BnbXQEmnlVCFtF/+uLf2Je99j0X9s054lobx6YDyXl8kHqLVMP7F1wx1BprowxfG6nEMZfjv/qPN89eePJ5L55/ytl/U67WjMtNMIoKVaTLL6pztvKSomvT03a4MEpR+0unD9nuvR6olMk7ZeoVMdLu17ZJEybMYgIYMYKiPidhaV5Naz4qXyqXBoCjZswaOH/+wjmvOf6Uo79882fv/IeP/58vPfL6lb8wcnC2amAWfvhqrZJyburDW677qtTI'
'~$b64_logo_siyah += 'M9iN4VKIWo69KKuH8r7UT3IxnrIWWb5K3KdforPFYLwn1X1Icweu5lTxsQWn/OANt8neok92YAaevyISQzbFHmvo2XPHFbdJdv0yta9eJe7DZ2ussBTBqifuhlG1G4zqLG5BA0K5+0DV5aESzdCQ+I+9XHu1yXkuTFMlRceycGMo8N7QK8dbQ5x5Npb7QlIeehZQavEeyipxn7hSlwq8E+UlsaWcJyucduww6UC4z4B292sEq3T/srOzaH/IVPfrbUubCuETQyV1fODamyXsipeDhxUG1Yu8ZvkTWpw4btGP0GKUSCs420SL+ir/YHs8NWYyyFzWm9vZbtcGeLLrA2+MoOoZ6B/kypdduc9xXffZzzK6dw9JHGFFcz3JQO2PDMQibRmtWAg/y2+R'
'~$b64_logo_siyah += 'gDUFrb9gPyqRKGWjVK1nsKTMN47FCwZY/PJXkbVaiI3C+mcNHug79Wz6jzqKStbCWoPtEswrFFEiwiB4nA+ORwixMRIZiG2oIgupMCOd7Z7PHD3lKjffdBN79uwhiiLqExP09/XzkivDuTDWBG3PvGqDNqEwJ+hkpE3H2l0KreDrgCoNB8f3TvKK4x82k60SVV+66Ma3U/oZsClFVeVDX/1q70uvueblc+bPf6XLnMv3Im2rJBEJbuaSX6H5EWQua91z77033vzNm+8YH58YttaKNdLuWBZsS1NsX/JenYImSUn6ewfmbt069uwTsvcyqzaj2r/w2POjJDHqfQvvybIsYDbBYskbg5dg1+MV1HunOzY9tb42a1ECRM2GnzPrmBMvLVdrJm21Wnjn'
'~$b64_logo_siyah += 'vHehPWvEefXOI85775xzznsfvs5vxc9FxRmMU3VeVR2oU1XnvXeq6pz3XrW4qffee6/ea/6fV3VA+7FV1aHqUHyWZeoDfu6dd86r94D3zntV79SoM2qcOnVZmrksdZnLXKtcic3Ri+cv/8XfeP77W96e8Knfv7l6MKRQc+JCSTlZ4HjncarP7E09Q6lE8XHodzz0+EU8VYDQP5Vdl3BOZDpuXVNbmAHhzu4+2b4kGvz1yzRRzMVOmVKRqSBZmGG4HWB4A0aB/nmciHBy7kIg+xFdCgcCn3sReiNYD1ukyYMF2WRqEGEObzY4zQjH5FJ0xXMogb3qBFzxMwGXe/bdvXyVTF6/TO1U4VDV8B4K8KmX6F9b+E5ieAUQNzNazYyWD8fgJLw2zf9tv96C'
'~$b64_logo_siyah += 'WSv52EfuCurpqC/S9XXR4vf73bpTnYsM5VbGXfWYf1uBGlNQZH+3/PwjjJiTPamqOpNQ4n5uYqPeRVX7EAmO3MbYjtuxBgJIRftJxPCQ+WJwI5TONe81UOfHx8c49dRTWHLyEpqNBkkcM7x3D1+/4atYa8lcitE8sUmR0LQrmSlxTuNPRCkZT2J85z75SIBVj83vUzHK7LJhQeZZ8pKXM7BoMT7LMMGWDMSgWUpp1hzmnHsJOqk4EeL8+a1ArHkvz4TnKRJtbJDwc2mPJERSVJOaq6GEJFmtVNiw4XHuuP0ObBSRtlLA85IXvxBjLJGNsTbaZ+MgpiOx4ZwD3+KREYWG4Fy+JZbQH3z1qY+Zk/p2qLQGj3/o20tPDn2EFT+tBCeA3vGVr/ScsGTJ'
'~$b64_logo_siyah += '6ccct+h3jTFR0Qx1KM5IPvJAu88qIeN7G1m7Y/uOO9Y+tPaeGTNmNCYnJ/cEnFwRES22/9IeKAzbS9fWphd6+vrmNbKsrKr22TD+1qxZE/csPHVmudZ3evEkBUu1Y/GEIEbE2uKbqNVsju94etOW6twjW488ckfJDM6d2ztzzomhejdGpVDY7KLgZ1mbph/+DW+kUURUBEUyn4lT16n5uqj9qmoI8/BhKcgdfIq/1byRRxvOkX1U9YvrJiw8hC2G96IBihUc4sXnl5iICEbRSEGcc81Zcwcuftnrz33jtz9/f28Bn+4fbdJExrlJRMJ+8lwH1X/MxYcR7hxqDz//ZLFsFUUVeJHXfSrFQ/bJANvKaFoXEtz+MlpBnks0G+UEhJMyj98/MR3ocY0Q'
'~$b64_logo_siyah += 'pZ6tURYS3OKe8LitlMsTS4+EjofsV03u70ig+UbgztfeJrtWrFDzrDcChosSS5wDTEH74iDOB9qZhgrnYsfUNsUrUCMiev1S7fnklXymFPEeD77lgmNDXqXagz13u3Y4/AgM3d8XoJgewEkiv5NRcCLp7731BqmvXAEm779hNVpskFmgWUTCKNu4j89TphT6QUbJpImhq9rID6GPWQzLk6zXO4k0wWuWM+WCVFPmMlKXcuEFF1Aul2m2WpQrVe69+x4efXQdpSTBe4/JZ9ZKhfq/yWfTTJDaKudiyCUJoskJSoW859YllByHRi2JgV7rmBMLx/3S63JySRRsayT3tXNh49d32nmkkwECMuopEcgpFQtlq+F5DSRGKRkJ83JFFUmuzZuzOI0UIs3S'
'~$b64_logo_siyah += '1qxsuYwbv35jYPbEET5NOe/c8zj22EWhFxhFnY1DMW7gg+uA82EG9slRTzPrSJNFUXjiGTMdrznj/qzuSsnusTlnAvyU+nAC6Ja7766u2fjYEWeee+5v1Xp6j3HOpXnvpzPybrrrcgMeFSO2Xq/vvueu739h4YKF6yLDU6Ojo1vyHaB673OsoAvW69ovFwttuVqbW6lFVaZuDSQAGzbcEc1adPLRSal0cn4+je7zaSlgPzAerLVqrJHGZGPzlm1bt8+au6i++9GNvbOPOv6YWk/PMYKoGOnAKd6HzUdXH1FUnsG8L0QIive38FQs+nGCiOnqLQe6oW+fE5UcvtQuv8W8xRn604qI3YemFNw2tOPJqJ3rpj2LKAYLYq21znk/c+7AK1/yW2csef+L'
'~$b64_logo_siyah += 'P1XtogN3Elz79XChTO1NKE6xyTxEeXXz06CfC6IffzELVTktJ4GYKRxQYWPz2HjCw4FQuC88WfTNMji3ZKmokulB5t+KKaF8PADgrl/5jmxfgZrVhZSZ4UUdEO3wCSQ07dzq7mOZasLPuW8X+yk+n0DUymhGcAfAyssPXwUrKqyAD1+t1WaFTyeWX246GtJJbIe9Jn4WEm5e8eWYOPN89HXfTL57/TK1MiTeLGNZWHS1cn6iVfE4H5HwCLcyyW4q1DBqyaRFJk20iwgRjE6glwHW+zsZ0z2IN/i8E9WBqFIE4eKLLw508XwM4Pt33IlLUypJ3K7EEhP6XyWBcq4RWTKeshHKVijlJJKKEWoGqkbpsVCz4ffVPCmWBXojodJ0DD7vPPrOuwSXZUgU'
'~$b64_logo_siyah += 'UWQHdQ51Dtdq0H/q86iWExKXYvMeXtUoZeMpGaESCWWLlCySGJWSzas8fDhuKW7ShjOtOkQ9LkvD6/3+95kYm6BcrpB6mD1nDiefdCLNZiv4xBEWJZ8vnEFBpmBuKjsb0PRCOYI4ARuBjT0tLXH+4g26sH8n2xpzT8sv+Z9O3001uvX735990aVX/NLMOXNe7pxLBTEFtF4wQE3uDGbz/paqYlTkkYcfvn7Xnl0/PPfCc38Qlcs7ULa2t6/78UZ9O8nte/2Xy6UFNkoqa9askSkeNABjW8eqMxYctcRG8XzvnS94wXQTOvJ05fFkLlyXE+Mja8cn6rvPf+lLm0/v3jkwe/7CE2wUzXTO5UisIAWxSHO7oGITacC2hcC17Yxp0K7xFtdRv8n7kNqV'
'~$b64_logo_siyah += '4NsOnrnSQHHMUhCZ8gLPmIA7GZFAR5NOs64QIwhLknaW4/wu1lqMNbiAEBhUfamSzFlywdHn/eiHW5JnztaprFol7kNLt/conJf6KWpNBnu9uOXYVXf1uw9UNT3bKCpAYzg/MswG0gNCquwzqqooPgrCWXe89QapB0huv0SxpE1SueRZQJ5FKvkuwOVLMUND4j++VOehPG9KKig5KNN0NMB+79n033LWp/7nVXqEwoWpR0UOKwrtbRhJfTjayCMAMgVyyaplmJVDaCXlw4nlFa2MSYVI9eenO5pvMJJGyrqK8scrUNP2Kizm32JXPjPs9iwj8jSPcadWtIYQEUlEyqRm2szVOsIlE0kUtCW1ylpuK7aTQWPR5AQRY3DOMWvWLE46+RQm6vV86LnJ'
'~$b64_logo_siyah += 'PT/8AX02sAQr1lAxoWqrmjCcXRYN30tIZFWUHqNUDVRzEklvBD1W6TGeXhv4qL0G+oxSQ0nGlfmv+nVsqQwuC7tnl5Ht2op3DvEOnazTf+IS5i8+mYHM0xObULmZ4DJQNaGaKxulIkrNBneCkhSQqc+/zuHLnHEZ5SQYvKNiIzZvfIrNWzYFmDJNcc5xyqmnkmYNXJa13b3Vuy4yTacAbyhkUUJcTYgSMAlIhNJKNS61OO/oB9g5GZ0UGVjFMv+TXzew+mtfG5gxf84lxx53wtuNCVTDdnO5y7DIqaLqcpqUemut3bZ1610/uvvu604//ex1RxxxRJ0S2zOXPZ1lBVcqvK4OGC9dyafzf2uiBTNmzZ7Fzp3JQZnk+45XqKqaiab29s6cc0YUx2Uw'
'~$b64_logo_siyah += 'TlUlVDJ0iXaHa1WDao5459i9Y+d9FRvtYtMm46Qyc8bs2Sdba013hjCSG9eGufacOav7VnN0ShhXlETWdihgOQOle9C9mAv11nbNVhaUIw2KmezXYTemPUKjXWPTRdPCiiHK1eZ8Gxb1+/BhkEBU6Z/Rtyia46re+6i7DC2U9XvLc04TOM4p2VRmwyT03zDCfW+6pfb0T9P8M1Iui2xY4Lr4Z4c8HBdKrv8+WEdPhsR/6krtU7g481MWjLYtR4rnewDrxvPrtsSZxnCETkEFhWCSahQen0xY/2wIH6csC48deV6WWOYequrs7otaA8awevlaaR0o2R9oFGD5KnGfupK3lSJ+teVoIMRTgYf3g4l/zMr9mdqmeW8PoOksb1t+s+w5ZRntHq8ZQvwy'
'~$b64_logo_siyah += 'frMHNcenNIkkksfl+4zJdgwlNfmHrmXq4vN+JV1OXrEktKizNX6UOEoobL1EBGMiSklJvfecfPJJnHjSCVR6ehgYnEFjss76Rx6mksRY9aHqMkrJhN5Zkew682yhmqpZ6I+UvkjpT2AgEQYjz4xImRF5+mPPzEiZESlRK6M0Zy4zL78qwHw2AgPZpseY/PN3hdeiYZ4vHpzBwvMvYK6HOQn0W6XPQq+FHuOpGU9VoGJCQiuj7WRcMVCymsOXSslKgC9NGP6IBfqrZdLxUYaHh4miiJ6eHqy1nH/BeWjui5flSU67WfYSyDASxaRqyWILSUyuKB26MS7DN0Set/BR5pS3HJH+yYrkmbS+H6d6W1fa8OT6I04/5/zfqPX2zlWvmRhjTM44bOtzaoch'
'~$b64_logo_siyah += '6JyqiNjJycndDzx0/z8fcfTR688555wRgP5y/3ij1djpncuC/rLmAtzS5gZ3V3Umd5KI43hm/8DgrMdGHt83IRwiMa9fvz4enDVnZq1WO7X7IyHScX7fp0gRo8Ya22g292zfvu3RWXOOHvvB00/HvQODs6s9fScX97J53eVyp412HaZKWJ8Cjz9AmR0oUnM1H3UONEiEW9kPmu16bWGGtJib187dFLGy71qUZQ6cL4iZeQ+8251Ccz6+tG2ZvKfAWbpM8UAMfZVaXOWefa+dAi4zcGFsiNGpUdeVAN2LBm+0lUv5ib0LCyUVFS7NfK4RcDg4LpAqopZjVFPuOnj/DVDOEJlaEs+ZiFaVJ/rKgRjydE/7cS9NAmjgp7J4R2GP8qO33iD14DQ+tf5b'
'~$b64_logo_siyah += 'Uemp8hIjXZ2CwyX7cA3cPrX3UWXZKvwnXqhHoaxouSBUdAC27EFRRA6iNTqVW+7k8MyfK2kpInaeD77+Rrm1SMLtTRBAhfP6FTc7U4eTptnIA8REOHGFAMFoUydbRuysAP6HD3QqKUYNG+VRJswuSjZBfNc+V1AxQmQsgwODfPe7tzNZn6BcKbN540b27tlDOY6I1YfqJydmxPm5MtKhyxty+FJCRVc2SlZvIB4qfTGxCUzGklF6DfRYQ2ks4/hl11CaN4/WyAjGxvieHurf+Dw7r/ssR79zJdHCo7FZhgHmX3QZWz/9YYxxGBsEmicJs1p1HBOiNLzS8IZWMQ9nJcA8BIqSFyFTpZm/K2IhNoYoskRZxFeu+y82btjA8N692CjikUfXkcSl4LXX'
'~$b64_logo_siyah += '5g1ot4pzbvljUStoHJp+mkvQhmERoZkhR/RMcNacTTNO+PCZ/cDOnyDDiaryob/6q57nX/XSa+YuWHCRcy4TIzaIkkhbRq2wUmqzCfLBq3Xr1n1699Ydd//yr/3azvxHWq1WadQbI161YaEvMtahPsgdqLYpC6rF43oRER8nSaWvf2D+tp2bqsDYoaSpNKfuP/XQQz1z5y88uVypLHbe+VyCpgBQ21WczT8lgWpvmazXn9q5fduOy6+8unH3HXfMnXPEEceWypUFAZ4MMwbFZIiKImJUfch0RowgHhcmIMSKUaeubffU3hZKUHVpD1ZIeE8Npq1narUj8Cja8dMzBnVhjL6TEPNPv7RXGcWKxePb0xfFtWBUw30VrPo8ZXuyvN/pMl+2cZw8A7q7'
'~$b64_logo_siyah += 'Hp+XM5fqFKrobtpDy4HRIK9zypyfDJ4s5rTcBMepcrJzgQRyWCclDXNqLc/Djb08wYEqyeBx51W5qBQRNzOadMkZHvh6Q2ML3nPvL3xVxnSFGlbiTlmutjna1Q+b0o4SkABzTrX/pnnVef1S7WkqZ7bhUD00bAzEmbJHswMn+wNBk8tXift0pG9ILHMbGU2R4Kl4yM1FuBwlscSHU5STAzV+98vWsm/fjZKFsRZrWyX+dMUKNcv2c/2IAHriwQFxZobF+p08wTjbiamQ0iw+ATdm0jzdip2tqFfx4jUD7xAxrItvxhiPJW5P8uX9I/FZRn9PL99bfRu3f/vbuUq/JxZPLY6oRJbYhp5ZnMtrFXNtkfhA4Mjp9yUTSCW1SOhrtThx6YVItY9Hbr+V'
'~$b64_logo_siyah += 'pjgQQxWoWZgTeebNqnDCa34N32phfEYrjogndrP9a59na0sZ/N4tzP7lt+GycE5mnn0+M+cPkLZGAq9ZPRWEVIWShmqyaZSmeJpiaKri8ro20zBA4YCWF6wxpF7xJuymrRVqfT1c97EP85EPfpCmQhOwWHr7B9oVUOZd6L/lJADJhaQdFjEuNLtMzjRMu00WhDjy/twF2/pO2PTI4GOwc+Wz1hnsXGerV63qOWHx4tMXHX/Cm3N9UCEoblHMjYVKozNfheKjKIq2bNn0g/vuvvsrp5555mYRyQqyyKxZs+p79+6dbDVbk6VSqQ8B78JjtB0jtOhVtVdmtZGl2tO3YM+eYTncSyrgyes++dGZpy465vwkSQZVNZXc4JR8BRMRrGrB5mzPlI3s3fsk'
'~$b64_logo_siyah += '1kwuWLCAsdZE/6lz5hwfRbaKampErO9KKsVktQTbHQpJRGusLeBCY03bGLeAMo0JgKJzgSsavisEycOGruCUFzxqKRYLY7Bg25WeCT1b1CO512J7YcjU59kx8DILeDWvCV1gWSGFPx/gM2+NaLSmvEb2WURF9JMv0jkeztEpKHsUVYk1RJnypJjdP+gmQ/y4cflqzBB4n3FBOabUyKampNK2sVHueus9kuY+cPtWoZfjuQ0wXKrPIjHlRfPdAB+5AfvWIUk//hI90kqbACOHTThK1PJMqAkJbqr9t5UrEIbQySonWeUo3yZAHBqeTCxRS/nRtbew6dpcyepQwxjLV+E/daX2eeU1rfw1TSW5GYg8uJZntSgbCZJ+Uf6qfbfHYv6Rcu2WdHgOMZCp'
'~$b64_logo_siyah += 'kIrme9HQAhcNkHOPt/zzm74qYyvOeibrNAJINBpAfUUQv00eEXBYyihZpLhxFf81r/5inzMjff5hbGW57B4T2CwijhNEIctSUh+IFbEYNI4pR5aKtYFK7xWriqRNXJ7UTASJDZqStB2fc2iSUNVVHFQE4hFYcslp/NJ/fB56+vjKq69k7R13kPYa1AV5sFIzY/Yll9Nz1gW4RgNsRFStMXHTjex85CGyGbD3tpuZ/ctvA2vxWUZpwVHMOessmnffStMKLnOU1DDZzMhSKAuUgZZAw0PdQ2oELwaHoYVh0inOQeZce0jIiCKZIRUhjiOq1iKpEnuPF0vabGKMwXlPmqW0sjRIM4jFWkulVMKrtDcAPvXgaPd9VAPrrgW6eM728u+ed2//N74NK1fA'
'~$b64_logo_siyah += '0LPXgVN94onyJ7/8uSNf+uprf7tcrR2VBTkuYwgEImttQAi8xYsv6OlqI2smJiZG7r33vo/PmDPn8XPOOWekUNIIZJGySycn9zrv9orIXOcd+VDxPtCjdDESi6u1Ui4vcHVqqj46mKxUnkP06aefLmOiubNmzznV5D3gbijQ5NVxIaORu6tLlmVs37HtidrA7PENGzbE5ah3bn9//0nGGHyu6Ktd46Za9PM6A9vqnTMPP7x2za5dux+qVCpNVbVZliUuy2LnXFlEksy5eM6cOQtOOumkRdba8FF3bSCym0krxrS1UVRRGo2GX7Nm7SMjI3uH47ikxtAUSBWcMcYBJo7jmUcdddQpc2bP7nPOu3xUIG9WdJVz0t1HDf+Oj08O1/oSz9r9SB2rcGo5'
'~$b64_logo_siyah += 'xwoLvCedEmsRXGywLuXO1908a/TWpRpxG657yHslyErQlQdYlFfmJ2NlLth7+WrMFbeF994ZrrU69c2bgGQeLNx6qEro4y/TefguYsjhn8E2HJn6QLVvL6zCOVaY4XxHBeVw/TenrGks5LFn038rqk6jXJLYMIM2BTajmgCcfk8QXRHel4NKtekKRIbEo3qpNZzkNH9Nh0huXZK6u73hda//hnzjZ0k0Kd6/Z/RpAVLvj4xJpEXd79InTUwJQVwkiVX13xkubb5fUhlQdXjv8OpwmnHkkUdSrVUhV/YXkVB95IoKYoTYRiRRRJzvWsU7rMuo4qlYQzVSKsZRloyqmyRO66hLcQRD02pkKVtLycT0xDHlpETshUvf/lv45hjGeM5+zS+z5wd3MBor'
'~$b64_logo_siyah += 'qXpUBZmEGc+/KvTdxCBxGQsMf+kTqFVKfYbGmjtItz+NmTsXHRnG9g7Q/7wLGP7hrcyogHVCY9wzc94CXKlC6h0iDucymuqoZykt50AdkNESZcLDiIuYlAqpreCiMhKVcWKYzJRJ52mFee0AUMUx1thCvQOvivOurb5vrGXH1u2M79pLqeqwaYrPtCNXpiKmcHpFtK/aTM5dtLmfbwNrnzVCKapqP/P+988978Uved3g7Fkvd5nLArKlYYbQdBZEl6tGWWPJh4zt5o0bvzC8Y8c91/76rz9dVFTFg59xxhmtdevWbfdZthU4sY1x0o1NKMEEXNvaOwDVSmVunCSVw3d8hM2bN1f6+mct6OnpXaSqWBFxuUqK7DeZHGooUWutGR4e3rN7+84n5g4O'
'~$b64_logo_siyah += '1jdv3jyjd7D3uHKluth7r1pkW1X2OV7NS1evGkWRfeKJJx6/5ZZvfXTW4MzHk0plLBZJ1VoFLM5VybJK3bm+Bx54YHDWrFlvXLBgwRlZlnnT7bxUNNsCUpxXnV6jKLKPPbb+ge9859ufWbhw4Xg5jkfK5fKIRFFLVdU5F2XNrLJ7z87alk2bLn/Ri1/8hlK50vUOaHswwRSjHR5BjYbPtjK8c+zJcq1n7NRXn9raXwdR4PLYYJod84vDEggUUMM3AYrktP9dhjhw32io+2GGYIgwgN0Y431WuDwNycNOIbupBEhuk40DwWT/SrJI4onjVDXMm4o9joA3htgr97tmsMcp+m8C51kDzndkxA514VoDWcYP3vqRorqUKfU4ua29T7tCpw7XmDSg5HdM'
'~$b64_logo_siyah += 'BTZuD8Mrl8UGXNaeUDkkdJtERM2MP339TfKNFUs1OmUOesDK9DBOB/kmZ99j6a5yh+BgFWjAl002u+Rq7JXHdEy2qSFGJQs9CrWfG0v3TgoSgeLVI1bQVPnXf/s3Lr98KZOTDYqdpm/P6kiu0JEzzooX7gNRxXiPNYJ1DajvgOEtyNb7MY9/DSbW4zCoqWDK85G+I5H+IzEDR6DV2Uh1EIlq6Og2srSfORddzKKTj5Wdm55gvGKZmPSU585hxgWXqdvzNBLXML39NB5fw/i9txEPCD4Rmnt3UL/3FvpfcBXZ6FbwdcrHn4Rz0FeCild8dRbnfPjjVGoROjECjRFkcg+kYzC5HR3Zgow8halvBG2g3uNrA+gRF+BnPA8/81QYPBaqs8iiEorZR3fQ'
'~$b64_logo_siyah += '5BOw5KSSdtMESNOU3t5e3vTrv84nP/UpSjbB5nAXVto1vbRd2FQjKxJbV/sxGEoioN/74qdmzD/+2MuOWnT8myNj1XkvIh1pxGId9rkwnEFwzntrTTQ8PPzQ2jVrvn7Saae1ocn9ZJ+cc64+2WzuyCs2sVhx7eZbnhAFUbq1GaFcqczvHxh4BvnhQLFz586eeXPmLCpXKnO9985KmBJzGrA6n3v3iYhasTgNiphjo6PrxkYntp1+9vEj99/z2ElHLTrm+KRcmu29d8YYKXqD2sYOC/q9ICLqnGPL1i0/WjBn3qNLTj/99lNOOWWyu42wZs2aapqmkbW29MN7f7hEVR8DziC0UsNUAOSTxdI1F6kYCQSW0dGxe+bOnHnfEUcc8XhfX9/wggULMu+9'
'~$b64_logo_siyah += '7t69W+bNm2cef/zxePa82UdufHLjnHp9cqJaq/XhcV6dkG+YAsHEgZdAjMkb7fXxyfHtm/asL4kZ616Glq/Cr1h6a4S2h6qnCt1FzYymGEY+c5UucikGxbl8OYgtah3io7BYpg4xHokN6gyZelzkkQbUjDAocGJzlDcllotTT7q/isr+jMe2LqXikoio4fjma2+QXdcvUysHSSBeOL9skEaGD0TNQxMnrAHnWP2G26SRCw67lah8Gs5yHSR7qv237z3rqgXx11+psxtwbuqm1n8TiLzydBRzz1Rg42Ko/lOG86by/heEnmbG7lj50vXLNBnegDIHPWBvsXuiae1BEtwSdOUQuvxZMnCjnN5SshKx12/UVBqUKCv42OE2VXzvjerlSLUqBqNBLzHo'
'~$b64_logo_siyah += '4dUqVWrVGuVSOdfGK9hfHSWO/RuLRhXvMtRliDpopahEBFg3A20CE8QmAmmB60GbIzBZDhRrNaFgSppIqYK6BsmcBRy59AU0/vNjlPpiescbHPOSFxMN9Eq6dydSbarp7Wfk5i+Q1uu43ghHsMPZc8eN9F9wPtIYxrfGKc3sRfv6aLUmiDPlmNdcTd+sCtn2LZishaR1vDYxbgxNxxE/gbpxNGugPsOox6gBE4dZI+NBPGoVkgRJShib5Psfj3edObeC5VZEq9UijuP2FbugJvREMN4M+Q2jHcfxgpUgYL2LfoyZAH3iiSfKd33jC0cu/YXXvLna0zMrS9NUjLHakc7CKajLgkxPgPlUBNNqNScfeuiB/+rprzx8/vnnbwu5uqt2yMWI9+zZM95o'
'~$b64_logo_siyah += 'Nrd0KqjCGim/g+YS0x3BahERojieNThz5qyvPf21mM7ckx6g/2a/+LnPDcw8+eSTojhOnHOpU7Xd829FogIKuoeoenbv2rU+Kcd7oZ/MNWcODs5cHEdRnKVZSqDXd7ENO3oouaqymZioj4+NjD3e29Oz49RTTx0/wDGOAzz00EOJ1ZKWSqX5xVJVuLubrmFwr0WpJIpgJycnm7t27VpvS6X1S5cufepg7+VNN91UrdQqNoqjEuCdFm2NQjrPg8tVaHCIWDXWSmO8uXHdA09tOOuMuZN8eZ9FVBf36FHOcXIWWs5Tge6K+TCL8invaOXNP7W5DqI6NBOEDJPzsUQNkgK4ICuVCmKhglBNTNA7b7kpwH77HodNw77w84daxPM7L51yEhdMmIwMfbPZ'
'~$b64_logo_siyah += 'OwJG8MkX6bEoZ7qpnKuc8NHyjFgbXAim2qcsqs6W4xwbMc9NbRzBx5Yoddz72htkV+GccJgkqv/1Ej1GmFpPsZtzZpuky1dJUDi55yeDIYfyUYU1q9CpjppEABZjlJS9spmgxBhYYOC/eRuf2Duf4xZ5n3kVCQanEgwrXU6IaLZauair4rwPCgnWIMa0JZjUe3w+WI364ImgGaSTaGsC36pjWmPgm+CCh5zYCHwD0nG0UQo7WwE0Q10v4iqYKIbdMOOss1Q+ayk5J4MzE+a/5GWQZeHDrE3SHU8w8a3/wkUw2giDIlUDIw/ciXv6cUQM2mhQLhlmnngs23/0AD3zZzDnovNwW9djmuNo5vGaQnMEHduG1rdDYw+ajoQZMAHvDJoJtDySOVyaoWkL'
'~$b64_logo_siyah += 'bbXApGhu+Cn5OXE5a05QxFisCedNUbIsxbkY7wKyc1StqJL3c16UjhIpXnGF0NWzgyblE3/x3pkXXv2q5bPmzr/UZS6VILEflnEjoc5oq55qQZxQa63d8PiG27Y8tfUHZ//q2Rs4COQkIvrRj360NT42tr3VaqkxRtooH5012NhIvfdhjsAI3nsfR1HfwEDf/M1bt5uDsCdDQt20KdGIeT29vWd0N5fa0J90b7qEnAJqGpON1vDw8NbewZ7hjRs3DtqouqCvt++EYlJDUTH59rddgZvA+XGAsdaMj49vaYzVn5o/Z+bubkZn1zEaQO/85jd7Bgb6B5IkOTo4ngc/CiOCNyaHaF3+xIF4Y62ViYmJp3fv3v3wwoULR1RVVq5cKStXrlTpStyAXHfd'
'~$b64_logo_siyah += 'dRxzzDEzenp6SlmWORERKwaf74GMK4TCLU4d3mUYEzEyPP7gloeHt/2fj72pGWCjjhmoSzk9ssxIPS2RZyG1FS6fmkJP19tctC73ocZ1Mej2F8dSFN9ypJ0zf+CEun8VJ+AjS5w6vt84mu8oKvtXb8Ui/qkrdaEqZ7Z8KMo5VI8viPtGzrM905CY2pt44UJjmJV5mshhINSC8OG4e93XefLH0en0hstKBnEZ7nCsz/Y+T/gWAEsxBcx5qCSawelWmOmUFD1sT1FUcMYws1HhY59+id5A3go3uT2MFoLP2tGTzCdvTNcb7DQYvIwZZQsxG5avkmHozORNKcE1aaR1JhmRHZpopGBwoh64IexyaapqS9GasQYrEUlUZnBwAGst1UrlJ8jLfUAd6hEk'
'~$b64_logo_siyah += 'GZRT0LwjEQlELShNQBwFpbFMoTEJ0g/MwjVjsuYkfUfMZvD44xhds46ZL7qI6qITyBqjiC2p1GqM33A9O+9/hN2VhJFGhgqkicFt2MyxjzxI78kn4xsjWFNl5hmLSe+5nyOuuIykZvHDW1Cr2HIFsklo7IbWJmhuhdZesBPQE4FaSAUqvdA7CINzYM5CGFwIPTOB0rM6M0nO1i6Xw98dUc1JElboHjvWttR8mG+yEZPPljV556q/Lx/3vHOfd9QJi99APlEVutc5409zF/UgO6Wq7b5QtHv37o1r1zz83dnzZ29dLItbxUJ+oNGDb33rK3Zs79holrlGuWQrgbWvEuVKs8HAxnf6N14xxnhEyuVK7Yjh4eFehPGDLT03b3q4d8aMWcdXqtVj875g'
'~$b64_logo_siyah += 'WIqk20C3S79cRCNrzdjY2I6xiYnt8+bN27Nt27aBgf6+heVyeaF33hV0fg0EqHZjTJwoOUYFMLp35CmltX3RzJm7usky+9DRRPQrn/1sPH/RomNLpdJc773LxVE6XLbca6ArMSrAxNjYI41G48nLL7+8nlfHOtTFIsrJPmZycrI8d+7co6IgKKCAeCngSd827SlGGABxaabbN+7+EU0zQmdErtN/M5wdGcgO0n87zAXmDtAf0gNQxA+4skuHYWf02W7cOov6+976EUkHD+TenS/iwLmRYfYUiSGhEvLc9cZvyqYVK9TsXJsv1IaLrEA2xYO0QTn01iHEn3KA4zvYa3t1mAe0jZEwlH64ykoKtmZGw0nuilwwRw+/UVmU9wmn/Bb4IH58lcBVqmAi'
'~$b64_logo_siyah += 'DuyUcYhKsBhx8dAkY/MnX6w3AB9avkoeW4Gaw1VyEcBOv258QI+hzkhYB0RjEbPNJnIPk2jNDoxN+N1NbUsdeeI44mMf+Q+OPPpmJhuNtsRU2MGYzqyQajD1yRV0DUolNvSUIhIboVkDN7YTN7KTeOxpqvVRysQkxlC2LcpxRjmpE7MFISbTMpaYqGVZcNZxzD3vbNJ6CWOVhRc/j433r9P5F18kIQl51XIvtmHZc8Mq9jjY3hSazSDLOaaWsVbK7ofupX/xMbhsDJ86eo9ciJw8yMD55+PG9iCS4UeHeeKG+0mzBtn4boaH9zDRauSVm4IxZPmMXDMZI+19EOnbgfbdgy/3kZkSDQypDyqDKh2IC5PPqRqTa3c6MudRn1Hr6eGBB9cgYjljZmip'
'~$b64_logo_siyah += 'x6GwyaWt8lm4wIoSBz4txZPQamsHHhb+V43+7b2/O2PZ23/lbeVqbbbLshQR60XIzbgD7JwTeIpqwVorzWYz/dGP7rk9iky9VrP1YhE/GHLxrW99KxqdGHXOZU0x5Yp6jxXBi0pXKSqh0gpsTVXVOI5lYMbA3MbwsD3Q5jqHJ+ULX/jCjGOPPfbMSqXSp6oZhXuMFr2BQmQraE8WVP3R0dEn0kZjU6lUajnn5s6YOXNxUkry8YBg4GTYT104fPJUBElbLTc8umdtVE6emnfGGfVDQKjmP//zPwdPmTXr7FKpFGVplhU008LkVSSMgvuiSjaCd57tO3c+4r3fexCItvg+KpfL/f0D/YsDHJlDn/kbqcXFIm2YVsWKnRyfHH7y0acfnb/oqEY3s3XN'
'~$b64_logo_siyah += 'KvT6ZWobo1zonkX/bX9260Hy1oGz3SHmoJ5lZOWIpJHxpdfdxJcfW6lm+dDBd/0KS22RxKcA6ed8q9uL8YUrbsPdeKWWdsG5mR6gDj1Yn9KRiQ/szinLc61QGRoSHR9mUWxZ4nyYLNHDED8ig8mUtdXeIM81Ze83w/xnsaNpH0bqaAn8pM4RkqMGx5UifrvleO0nrtQVv3aT/Mvh/OsiACfN3aNsJtOGWEFNAMrW3zkZBd3ABiNROa4741D1qqpireWjH/l3Mm0e8BVKIR3UVf1agj/bYBwktiTXL0rzQdXICGVjqFmhasM8W814eoynJwpzcs5DWaHahBPXbeTqo3qhOg8njhmnHIe79ER6jpilumMDYhMkPpKxex5k6313M1oV9tZT0lxs3fgw'
'~$b64_logo_siyah += 'iLHt/h+x6AXnIlkDJkaI+mr0vuIXMeLIJsewPTFPf+9ebvvYHWgvjHvYnMIuB+PekKqQadj2ZYDq04huIgeaaHpoKoxnUAcms7BCBWug0PRvQbDfDS4X+75JcZm5PRVO7m/h4xKxNtr8hnzJ1o6/ms2MrYzBRFtX7zDZTf7pHS+tXvXmv/ylgVmzrnTOZ4jYovrwLmxYnDoQ0TCTp+3F+p67735g/fr1mxcuPMqM783m33777a1qtZqmaeorlYoP1PNxEZHYe1+u1+tH7t65s9poNFu9vb1dQzCCqhdypZHg9O26WlyQJKUjemb393nvYxFJD7C4l4H5AwMDz+seD9hvCLjT93f5rKYqu3fufFCd21Aul9V7v2DGjJmnGWNwIf9IXrHu21SW4JZh'
'~$b64_logo_siyah += 'jDWTzfr23bt33TOvd8bmItnuB0+KiOj9999f6enpOWqgf+DUTi8vV+nCBh/FtvdLbpwKdnx8vLl79+4njlh8RKs7AXU9PiLCLbfcUp4/f/7CcrlybD6faAQR7z1GC39VzWfvQu/TGsv4aOPJR+7evOV1b7giHVpVsMPDDvlTY7oEOPfZ9N/+J+MgclrOGuKW52kHvysCKw7C0Fue+7ahnO+mUAnlF1HUcqSq3bJfotuNnmw8p3glPZwVd+6yYDPPk2J4CII9zlQmewqyRhRzoYGZXmlocPE6VIWtkYHMcdfyVUGea8psTSX+cd73KcHZ2qVRcOhNTtoKjLQZVcs/f/JKza4dko8c6nWEMQFJd+zRLV7ajRaD0noUVjlYYQbZWh81W/cAiwqrcOcd'
'~$b64_logo_siyah += 'PX011JcLmkPH4iWn2RWiweodWZbiXRY82IzgrTA40IsHmllQzY/xlMTnVjgaJvzEUjeQmWClE1wCPLYPnt41ya4HH2De2YZsLCUqVZn/iy9CmnvQ1l68WGwibP3Cdewad+ztiWjgg2umgvUeGwnbntxIY8vDxIMD0GpiRDCDNfzwk2ERGx9j/eof0RowNBMYdpAlgnFgMyH1goghkoBPQE4WMRY1NlSjDspe2b53jEmftk1Ry9UalVoPjTQjdZ6WC2MIzgdKVCmJqGvMCX1NjqwJqbeUkEJ9oy1UntOwDEo9g9GpXoD3fO0jldOveN3p8489/vestcb74BGgtDFKfDe7M5+wNNbK6OioW79+/XBfX98MVeeduIvGx8dPbTQmJsFm4+PjDiDLMmut'
'~$b64_logo_siyah += 'Ladp2t9qZaVab/+8KLJRIUeWFYPXJuCuLicq7cdSp1qpLoyiapX9RJeLxX39+vWxtXZOX2/f0ShYVXG50ajpGF7nUGWg6YmImazXx3fu3PnIQF/f6Pbt2/trldr83t7eo3LelHRNdT+jAR8ow4Z6o/74yO69j1917ctH9x+P6I7h4c29s2bNOLpSrRzhnAsMGmMwLpCOCmKNERNUP70nimOZmJjYuXfv3q2LT1w8eaD+XhHbtm2rnnXGWSeWk9IM55xKR1EMly/dUqjQBLamAuwdHntw68Ydu0546QntjUPhbI3h0gT6cjsU+xxOau3klrteNdOUN7zhW/LkwYxNiyReHuR4YEk2hUqoGA9wng39pZCY2oWO44LEUst8nnCKhfvAScfnsO/9r7tJ'
'~$b64_logo_siyah += 'Rg9H+NiHFFOIQnsuM5aOmtBhTltwDAyyac/yhDd+KnLKh4K3p6AlmvdG06YjBlb++5X6peWrZOczFovuBFfPRiZiU0tt7hVsRFBj78LB2dxg7+HedLY/8mkThTkAr6oeL66VoTkfJUhrmQ5TzQcfMxVPq9Xk3LPP5pW/9EukaYtSHMPkJJ//+Eeoj4/jJag9ONEwNK3gvNLMuQ3BZy0MOtcsSGSoGk9ThE0Pb2TeyQOo1jFpCeIy1MfC1iEq0Vi7iyfv+CF7YmEklwpoasGZUFrWsHNvk92PPMIRZy/G1cfCa8kysswRJZ5N313Lhk11xivCrpYy4gx1DeLHdS9Muo5jYaaFo5/iyVDjQCwemGhlvPy1r2PBokVMNlPK5TI/uudebvzaDdgoppVl'
'~$b64_logo_siyah += 'ucGpbwsBe+dJneekAUdkM7JWp1PRLTunQISKE7a7htuR0470MNVb8on3vm3w6rev+M1qT+9RWZZlImLadHgXxKkK/2kkvC/k8461Ws0sW7bsYq96dt7mUXUOjNHQDDRFT00lEDHUe08URUmlVOl33vt9LuqOSzpeIRQMOXqHEkXR7FmDvbN/MD5eBlr7jyHs3PlEecbAwPxaT22GV+/Djiu/LunYEBWGNyLirbXR5MTE08Mjezaecsrpo0899tTRs+bPWlitVXvajuWFLNszk2r7R7v3DD+Wqo5C2xPrmbCSqtn9hS9UTzzx2EWlpDSoqLPGBiMGwta0rVBSGA/lKikjI3u3eO93z4nntA6C4aiq2n//93/v6+3vP81YY3zmXSBm5vB3Ye3T1ZBU'
'~$b64_logo_siyah += 'sFnm2PnU7gcq2jcuRvz+i4V6rpDnRFqbUqSRoeSVsUy59vXfkptz65QD7vCLJG5jLomEvtTTUM0FhA/BDo0MOOVHv/BVGVuxQs1qQi9L4PK2i7ocvscU3uN8Hq3YUBw+S4gMif/ki7bWlAAdT0EzU1FsyzGpnu8/Gzg0P9inpqZw+TOu73OnMK+kiWU+3r0AuO76ZZjlB+hdRgGBzPZWGBuPSAaCyBYN1NwHMMmk5E7qTwZ4Q1S9z7URciTfB3aZLzzYpcBcBCMRqg0GB2fwnj/4g32e/NvfvoXNP7yLSq0aUnMOT7Vyek2UJyLxQb4rztUnlGCC2h8ZHn6yzhlPP4b0TqBZH5JUgsy+KrY2wJbb17FxuMGOHstIBk0VUiS35wk1a9PB5oef5Ijj'
'~$b64_logo_siyah += 'E3Symfc8MvApbqTOA3c8zR4r7PKGPRmMOcOkiqYi0lTIxOBUgpxErl1ZfJ85xaujlWVE5Srv/pOVLDhyYfsc/PEf/wljjTo91Z7c96094psvpMHD/qz+DJxHWp4sokvJqn0Bexs0bZ6a8ZG9I8Vc26FYk19e+frq0te845qB2XNe6YPHm+3eaooWVVt+5RbD6drhspVrlbJRqZDDct0cYfZJCkaNCTOv3nt1GpzhfUeRMa9fQsXo8e0+bmCneo3jeKBW65+9detWc4BkbT796U8n5zzvecdXKhXx3mehfy85qaRzWLkOS9B8tJbhkZG1jUa6yxiTjtRHaifNOum4KIrIsmwfjz7J3VgLTzUVwVorrVbL79q567H+/v4JEXGH6r99ptHomzFj4AQb'
'~$b64_logo_siyah += 'WZs55733YjAdbcuAWxYfrkA7857hPXs2JUkyeuSRR7b2rxBzcglPPvlkXKlUZtdqlZM6G6D89edwbQGJFn5x1lozMVLfs2H9tsfOuPDoRkd6V2X5KnGf+IWRmUxyburbc/LPtdAuPoIpR5RajscE3nDtN+T2FUs1Wr5KDsr3KBZ5r1wuz8KGNWe83NHpv0n2qSu1T5VzsgIimAKLvelIU/Lh8ykmnKAsghLPO1U8J/ggL3rYwevYYFLPo43hQi3l8NVil5Dz91ueRi7fqj+2PY60d+Q/UT2YO0mpwT4PuO7grUNgO+u31hl7OqJkRWNriXbFidkMsJbZhSzJw+od6p20OemK5vokeYIybYsPVY8xBmstSVxhzdq1bN26lcw5JsYnAM/xp5zKcJqR'
'~$b64_logo_siyah += 'hlEYvNjQhxJDwxsmMUw6oaGGptrwMy9MeMPOlmFHJqzZZdj4+AixDOObo2hjLzR2odle/NhWNt23jvEYRhxMeMO4FybU6IQ32sh93E0s7Ng4jNu1ARpP4MeexI09SZQ+yab7N/LYNsdkYhn3hgkMdTE6iVD3RifVakOFJtBCaKnQREIiVSHzhqYXdtWbzDvyaAYG+mk2Gkw2JnHO8YPv/4BYIkSCTQoSkq7kyjBN5+g1TS6bq/i0sEQJxI/2Oy1d/F/hKVAO4ZosgK5Ztap6xLlXLpmzaPHvGWNKnYfq2oKZjnJ+0JxsX1jt5zQeRcR557133nn1TlWdeuecDz9Vr5n6zDmn4XvUi7W5sachandsaXvgSVd6zhtfPoqiWm9f3/w0TWvdLMV8sY8k'
'~$b64_logo_siyah += 'y2YNDg4sISQv8cVYg7CPArjPyxExRlqtVmv71u0P9PT07PXex0mSzB0cHFzUpi1rmJQLttmm488hUpRbdnJycufOndseO3JgYBye6XZQ9BDXrFlT6e/vX1Cr1Ra3P3y59J1rD3eHc1sYmQJmfHysOTw8/OTg4ODYypUrn7EIeh84lw8++GDP7Nmzj61WqkfnZrJtQg3drgaq2LBOeREYH5vYsP7BTU9edsUrWsUZX5G/wyatLBHhqHwRlWezkEkANfa90fXvYW5Ivtd55q1bUV4iQ1SOQou+6fnIZItLXnuT3H79MrVDt0l2qEpoaEj8J1+kNeDs1B++EioSU8uRZpp+Hzr2OLkLwTG5Coo5FPQmhR+b8lgasQZApijPVah5GMf5U3V2yMclELiz'
'~$b64_logo_siyah += '0OKcynMNDYlfgZprb+YBhS/VYmIKZf9cG16ky9L1xyCi/Ji7mmIV6jskN2YFK8xT3NYQcWstFoM1CtsrC7YPh7vMyTNudL9XLeizYVwh9JvUiMFgMRpUSzrexCF6qjV27dzNIw8/QmRt/mkzXHTpZbSA1Gu76mkpNJ3QVJh04dZwSsMHskbDC+NeGPWGvc4w7IQ1Tyg09uLHN6Ej6/Ej6zDNDQw//Ci7t43iygFAnvDCuIMJVRn3hMfIhEmEXXuajG7bicl24ye24kZ20Ng9zO13t9johW2pMOqNtjCaIjQ1wJT5TeteqDtDwwex5ZYKTgxeDBLHtFQ5/+KLqfb24rOUSrnC1m3bWb/+MarVHoyNghdY4QkmFmOglXqeN5ixuJbRytw+fbeuNbtD'
'~$b64_logo_siyah += 'oi4lT8Eh7U5V160rPfLEA/MXPe+Sd1drPceragsRS77IFsy7MGRNe/bLFIlCCPCjAY/BFybTgcspxiKIERHJ/58bnKsa9WpE1RjvEA2ealiTD8N0+agpuSJO281aozi2td7aMWmaVoukUfx7+4O31wbnzDmuUqudXCTFjtiA5LZDuR2rz4KIszG20Whs3bZt24ZZs2btfuKJrdWZM2curFQqC733KkZCEdtljNoNDBf0/ZGR4cfG9449NX/x4vqh+2/DMwYHB09JktJRzjlvyC2DfE6FpdsFUADjjTFmZHTsqYmJybXz58/fNTQ05IvXvF8FJ41GY2Du7LlnxHE8IzBI961ci42pkDtS5H+/6+m9P3r6vm07T3hpm+GkhccYLr64ZInQXD1u6tT3'
'~$b64_logo_siyah += 'yAjxM26G2AqxNfnX+91M1624X2SIIxtusSVOLEkpIk4sMYJ3ykNN5e8RLnndN+Stb/6ObNcVag5HoCjscQycaWDRVCohEXxkMF55pNofPwiwuGOPc3nJ7mMEwUHHonPzVeDOt94gdf1x7HGEy6bax9Igz9WZf3sWsbK4VBy/U2/x7ZKlbA2Jhma916ANngpkKE6ChkaG5loC+a34efv3+1rg/Fjh5dAjUdFqVheKdHcivNpgxUv69E2P3dTULpXpSqnn4ebk2EZEjhMkMIREuvKptL3IA0bj24uwsYZGq8lN3/gmVzz/CrwqaZpx/oUXMXfOXBqjY5hSQhasVxTVoAYS5FEkEiU2GmTzVEIfKE/FSQQPblQuf6pJz+BEGFWIwFDmybuVUYW6ESZz'
'~$b64_logo_siyah += 'JmMzhw4FJMsEVRO6ZU1l+9OOwTkW38iwwLoNCXdv8tQTGMuMjhMSb8MLDQ1JLlXpStC0+23hlBjEhsqsliRc8/JrwnWSD27fc9cP2bx5E/19A2SZC5JmRtodmEDdy3j5QiW2SpoJtu2dooX/u3aMnAXv5LFDNmlV+eLK3+g/7erXvbZ/1tyXO+dSC7ZNJMnFJsXnGh95L0HzCXNrRL0quACtOZwWC6Y4aVeXQZjZdR8cFtPWJHK5/r7FqHM+n07Rrmyd97jUYETDLDRQrdYWJon0AwnBkEEARtZt75t75JEnl8uVOd45Lzng5/PjLqo9mzs+gKqIMD46vn5kePfmyy6/bPzbN900/5hjzlxUqVRKzrnMGBOwwqIniSKSr/Rdmu3Du4cfamTZrgUL'
'~$b64_logo_siyah += 'FkweQJ6sPcLwpS99ad5Ji086rVRK+rzPMzyd3FlItRk1eOPbleDo6Oi9Tt1jp5xyyshBEqiuX7++5Jt+1uDMGadHcWSyLCs4JVgJThdgsAKOYqRHTGOy6bc9ufO+3r6Beui/hZPfBZed/6xVAwKq+rhCUzpuP74LUVdot6pdTgrxORcoKUACDSLCoSUfrnPV0OPcKsoWFdZjuL9uePCtN0g9p8+blUPoVNypCyaiWi4vBaHipk7BHieykHlWL18lk9cvU3t50fsRLtuH7NGdbPYjmmhO+BAJ4wGrnqU9zpdfrr2jLU5tjyMcRtVfIM48W5utIAf2bFwdJH8Lr/2W7PjHK/WqmZ43qHKtwBnWUI26UaTuFsUBaM4Fq7nb19gppEG5RjrbsKlh0+LZ'
'~$b64_logo_siyah += 'dMgEdzmX+9u4jYzGHRF23GqpB2MnQ+ZeWZj1madG7t87UJp7n2CPU8GratjnS+Gt1d52BwqyFD0VyLKMyEbccsstjI+PY8QwMTHB0cccxaVLL+drn/8SPT29ZFmag/z5GQsqD+oE8Rpm18SHpa4FtIzgBLaMe9ZuUC48XUlTISorI5uUBzak7IlhrzO0imSkQsOHqy1TxeekkAkH6zbDSSd5NDOYOOautdAQ1cxIGxptKKReaKjiFTKEls/l3LWrWyNB5SK2EY3JSU4/8ywuuvRSXJoiJlQSX/3aDTifBYapSnvAwucMt0wjZtWUXzgqJfOGMO+838Uj+QKKRqmaSVepPQgTcGA8X59c/Z/lmaedc8rCxUt+I4pjXOYkI6jWq6qIcx09RBOAQ8nV'
'~$b64_logo_siyah += 'UyTHjYwEV4F8UFjEiBpn8r5ZvrMKtp9Yk9vFdBJLu9/aJssUKv8mqG20hXTyVcFrSEwAcZLMFzEDxVkoyBX/9Yn/6jlxYMbJSZKYzLksVI355rm983JtU7MCSt+1a8dam5nddmTEOG/6Z82adUJbJqwLaiyIKiEDBNWayEa2PllvbNux46H58+dPFInsQJDwpk2bytbaGX19fScYY8T7fGsgXWthuzruNCTTZnNyz649ayqVyo6gGa3PkEATEW00GtXaQG1+f29fe8A9n67DtRcUbetcqle11tix4cmdjz+4ZcOSE49rdQZ+c4+xF+uMJpyZTVVZP8zCRxpsUS5vJYz01TGkuHIvvlFB2QQcCRM70Noc/PAGdHARfs0qlKWYU+ZgesbCezvei87e'
'~$b64_logo_siyah += 'gd+Zi/QGhf0DVznXL1Mb7iN+qgYaa5agGnQjL/ZT1I2U3BWc3N+ukOf61JW6EDg9l7IyXQu9HgCWUyBOPXvKLvTxpppwCnucsRaniHKMD9XQoUu/MJROqtz95u/I9hUHYZQejsCoqMhN0gT+7fpl+h+tCZZ4z/FNzyJj+P/b+/I4uaoq/++5975XWy/pdPaQBZIQCIQtoMAIATcYFfmJdtzYFGQbfuI26qg/Oz2OP3H/uQuIAgKj6VEZRQfEJQEjawIBwhIg+9pJeqv9vXvv+f1x76uqDknoACrO1OFTZOuqeu/Vq3vuOee7tLmu+B6u2+Sc1HxaSJRJLBMCWORIIMXAYURYmCCrRpPoiJw7BICn95vgetDDANA3c+dj09bmnhKQx5MR5b18SSGR'
'~$b64_logo_siyah += '/h1T/HbmRl2CBHjNde+qpEZPyAtaI1AKjz7+KB568CGceuqp0PlhKKlw3gXn4a477gLJAEYbvxiiJgslqW48JNlNOC2x55c5BGPFEv60ATjhcCdcp9KERx6weDLPsC0CQ1agZIWr4iwhdjUijJ8rsZY0zMDdGwn/MJBBexthzXqJxzYOg9KEMgQqcEmuYp2YimaCgWup1pGTqC3Ibm00MEJjsFjA27q6kMlkUKlUkMllsWPbNtxxx50gIsRx7BwP/JIMIoSCMGAV3jnD4pCxVZQT/clkI9G4SyKwkiQ0yae2zXznGuBbe0VQMnN47YfP7XjHJ754RbZtzAStdUwe9l3HYRAscSJGXPs2CrfF5qSnA1vnsbKfI3GteUo1zzQnI8wjKn0nre+ukyFb'
'~$b64_logo_siyah += 'A28kEzN25JlEftp534FJAkin0uMDEY5fsWJFC4AKAGzatCkUadGZkJtr52FtzXstAeELMECSDYysVCqlnX19a8ZOGDP0xPbtqWwuNa6trW0GPPSw1pX0n60Q1p93bbES1Up13datW58+6aSThveBVE0+4zAMw46WtpaD3IRe1MGMdWlMXwG7HoiUUhTyhV27d/VtHN/SMrC/L/KajWvapo6benA6m5nIzKbx8GvjwgaDV/YVbH/f8Kb1a7btfP/7Pmhwbb1119MDrhKOIvj522jak052ChWDe8+/gzbv8+fu25Or4n9dNppFnqm7G5RUX6u9CC+Nls+1RyV06Ft4HGscqUdvFKpig502GHkWJLCAGBMOQAWFtMWq1SdjA+4avTxXrepknB5KpCKD'
'~$b64_logo_siyah += 'KtMLUzeEa60tbXyNAwd2uErOIRYpAvCIf7yk6AaL2WfiN6HEGV5nVCaJbq9Jri6TNigVngT2bdiqAHAXumTvs73VKfT+u4hyx1tY7QAmT4woPAVa7mLOD0HYVsswzm6RQWQ9ucbNTCwIjZzYBPaudYzbbvtPnHb6aUil0zDW4rWvfS3mHzMfT6xaDSEENLPrgZFnY7ErJIiJtfN0hALBWkaZDYgJIRiP7AC2DBEOmsEolhTue9ZgtyBUqxJFdmCV2BJrEOIGjLRbUAQLWHpiwGLLUA6d40L8euVO7PTAgrx1s7bYumSmGe735H51fursl09HhLbsdCaLURkd48ejq6urYUujcNfv/4CtWzcjm2mFMdotodZVTcSAIYmUAM6dZQAhIYVGMg9DomXp'
'~$b64_logo_siyah += 'Sx+Gt3wU4r5Dr/p2lbsgaQ/ILDOL3k8uyrzugn8+q23cxP9ltDaChGTPa0s2+YI8L21Ed8UnHF8JOdKwYE98ZuaE1tCI5aCakWcy9xEeacu+OcneX5BrfTo/7U2sg2ov6jw7jTUcKNWWzeXG57dvr7WSNmzYkG5paZmRa8lNs5a9zRnVABXGXyRJ7rOBNSyVpEqlsrF/d9/W2QfNKKzt62udNGXK5CAIJltrWUpH0UBDxVpfLMifFVAYHn5scHBw62GHHVbZ3/xt9erVwcSJE6ek0+nx1lpTM6un+vWqi3wSLFsWQiBfyG8o5PObTjjxxMK+Xp+ZRe8tt3R0Htp5eBgGLcYhYlUNFATAejUX5w4havjWbet3PVcdKg41zt+w1O0jmfDqlISoaGiM'
'~$b64_logo_siyah += 'kv/mb8h7GExLF0Kevmy08xWxh0DZyOqh8fd7eqX1vLhVldADtjGOJMJki9ELFUcGD1/4a9rCYOr1VjPW4tSU3MMeZz9ACukGUQ/09JDdq/nqC8zfiPDaA3BWl5FBLNhhZA+IHrCXz8Ida32jsboP9BKc2uWiXop+zGatEGJU0zjy7uyxwVOF7di0V3f2RprAPMxjAIhl9RdVW/qEhc41/n3SptxZXb12UnrOUoY9mxDHrl9gnZmiV4VPZnEyUUN3kppu1y4UbrvtNnzqU/+CCRMnoFqtIpPJ4KIPXIzL3n8ZcrkstPVtF4YHXLg054b9YMtMsWUI4bQRK+yEnfsrjAc2SMw4lrBiFfBYP6BTEkUjUbbEVStcxeArLyLX8I99SzQkQgXAj+/N46DV'
'~$b64_logo_siyah += 'AvdsqoACCcsCZcAhIpHwswgxXKtSO2ogGc+grWGW4dpz5UqM888/H9NnTEe1WoVSbtH/91tvRSrIIAgCb6LpFmNrDQQBxarASRM0Fk6IEcVOMut502RCnYbMAiZI/cEXNc+LVT/+SmbSsa89csqcwz4mpVSW2UAISOsU/RPQorHuurBwbuN+YbcWYOnPHwxoD6oTXMdfNpKPra/cuMFWxta+9+5/EoIMm5qOVuJYCiFgPazdtQZNkqRsEIYt6UzmoIIttwPYzsz0k5/8ZOyMGTPmhmEwltmaRHNXCDGCV5aQ461frQcHB5+rVOKhY085vPLY9WtmTDjqqCPDMGyx1mrXqXVu6tZXbombeSJZZdhg244dT41JpYb9wHxf9AC6+eab04cffvi8VJhK'
'~$b64_logo_siyah += 'GWtiThJGXSCzlugs16vnvl19jxqiLfub7z3++OM5GWamj2kfMx8jHZfcwUi32bDGQpBkCwsSJPJDRbPx2a2PjBs7Pu/HS0QgXnwaLE5jQffVZkqNEoJ73VX7/YSMDCImb6R5GlssOxDhYPqrkRCSmRcDr0lJZ+uDUQgVez/m5QCwdCHkol7SS7o4jPI4zbh9nuA9Z3C0N11WgID1S7pYDnRAdHfvnYCxuOHXI56AWtRD0a1n8BEWeHVsRkdKl46UvqYtdKT0UZupNlRY+/Jp65rn2sdde7m2+4uueeBelxwtg+km4Hhjn5+w93G/Wb9BuHuf7uyNCa4HPRZgulfTilPFxfeBeXL970e0Ka0idYNh+1bAkoUFW7fLFiy8B4b1MxW3UFpYp7oOIJtt'
'~$b64_logo_siyah += 'w4aNW3Dbbb/EJZde7IjDRmPRoi5877vX4KEH70c6lfXyEVxTs/CbWide6kSQwBYIHVQOMRQQGvzXGgF9u8DdT2r0CwGyAhUWXLUOqalZwNQwnM7Hw8H7iGIIkASWb6rCGoNUSoA0wQoiD//npDUZMSiZuVkPMKlN0f3HI6VEVK1ixrSZ+PCV/4RquQxtDFKpFvzxD0uxbOndaGnJIY61I9b7eZFzubYwkcX7ZxkEglGNjVsOEwxzokPpzMstCaiYaUs0dvwyYAjYo5/Pjz8e3vqTr0x5w6Wf/Vgm1zrHGhNLKaW1Fpb3Mg72beZkFiSEkCN4JQDEC3RhxCgF51mzJU8zSQ7agU7cZ21h3UaHmRiwQRCoXDY7a0df3zhmfs4dcDxxwvjxhykVBMYY'
'~$b64_logo_siyah += 'TX5XJGrIhoRf5vG9lslai51927fIVKqwevWOIMylp7e3tx+bmKzWR8EeLmN5xMyTBMlSqVTo6+tbO27atPLe5LkaEl5KSjkpl8sdA6oDXxtV9P3Xy8vYCyaCLBWLQzs2b13R2tq6e2/zvSTh7dq1a3KuLTcvl8sdaq211iFWIRudy431s1ULZrZSSFXMl9duXrP9kTmvmV10iZMpad398I2laUyZ4xrtUai+N3n+jMTpHCpjsaYSuLnIgS6kf81Y1Au7pItlNY83HIDHnYwMYiXwh0Z6QHUYRwI4UrtmgRgNspEIYIOZHum5z7plj+o0uukNnDOEr0pCq2VEzPuvrD0pnTVj+Vtvp9IByXOh7jm3rzK556VU0T5mn8HvDgQWxGYf12/P7Ob4g8YC'
'~$b64_logo_siyah += 'v3mhirS2Y+nCItELGIL4EYArF2BBsAIrGkVdXb+m3H6nSA8/DlJHwuqYQNJwfSAvvemT9Ygzx+onMAlIksilW3H9D27Cuee+h1LpFIzRnEql8LGPfwxvP+ccBD6NCyFqVUUy3yJm6MS7lepdYWEFpACeGSI8+keLTEogUE5Cy/jKyyUn367y2wJDBOkAFKwgiNlCKgkZSFS0ddYlLKAZiJgotsyaGbGfuRnfRrOUVAfJLlwgDEIUCwV85jOfxpSZMzA8OASlBKzR+NKXvoRiuYAwDDydxN/wXl+oWAWO6rR4+0EaUeSrNx6JVG8Yw1kZQFkKft/26ed2NrYn3T6B6VeL39P26rMvf1vHxIPOMsbGxJBGG8/2oJptitvsO91JcjY1DJBYv37Dn4r5'
'~$b64_logo_siyah += '4T7hOCAxiKwgssSSLflF3UlskXTu1X5+KtiXnux2+BawIG1tZnh4eMzkSZOOmHrQQROY2bKHlSR3m3QlESUmPQ6a5zY9uZaWSdZGnQDkI488kiEbTmhvb5/FvvIRwmloeqhF3UHAvQ4LAVEqlco7+/q3tre359evXz+mLdc2M5fNzrLWsiAim9x7bCB0nTVP7FrDggRKxeKWnTt3bjruuOPK9Tbj8+dvS5cuVR0dHdOz6ewhiXo/+02QS+jGCROQgAETEVkhBOXzhbWbt217Zl+vnyS522+/vWPixElzw1Q4hpmNAAgkagjSZJNoCJCCoLW7Fv07B1Zt3za85eNXnBbVKqhuFugBB5Q5lgQmsn1h6HzDQgptseLS26nU1cWy9wDnYn+tSOS54hIf'
'~$b64_logo_siyah += 'woxj41FobHqzi8Awnk2X+x7Zgx5wQqgQVvUopcwIInJ4p4tvPIPXC8IjwiKWAbT2qnXWQLCAkAbCMIgFBFkcQgKXScJJZj9u5ntsQMhvYn9/4FfKVfQ3nMmzhEWLtrBhAGj2TTqCFOxMapNjBEGygSDpAOTWaYUzG7AlsBTgpBnOEgEYpxDwYY8d5H2ocjdWcTZ0fnaP2YqTHHtBsWUA6EWvBYCqHfh5SnW+NZWaMx7lFVv3aK/LzbivfJA98kZB8ivM7lSdsoVo8CV2yiPcADxxaveEXDaHFQ+txA+v/zGu/OClqJYriKsxzn7rWXjrWf8Lv/zVzzGmZawXyq3j4G0DYVXXhxfMFtBOUhACgEwDFQbKWsBSAk9xaEvjl9FkrTNMvsZP2EeJniTD'
'~$b64_logo_siyah += 'kISxDk1o2KmdGHa8KKeC4QnXNZMrTuYPkEpiaHgYp52+EBdceD601gjTKaTTafznbb/Enb+9E6kw7Xz0qN7iI4J3P2d86sgIbSFQjq0Dl4wAgoxovgtmAatSP8celBAC+PHexbnOuSccNXnuUVcKGQi2mjnhu5GEsQZWWCf6DNTaccxspZRy4/qNK26//bZv5tK5QV0uVwxQVUqZGDGEESSl5DguIUYAIQRLa5mIrLWWlTSsRZqCgEWAEBGzUEAgpWzfuGnTzFeffPJ506ZPn6i1hlLK+QX6DGc5adexh3dSwmBAKpPpYJbjVq5c2dm3cWM4pnPMQbnW1onWsiUi8uDbWiJxdDbPgWMNJRXl8/ntg8ODW6dPn2O2b3p24vRZc2aEqdQYZjaWEgt6'
'~$b64_logo_siyah += '9ps1GtF9TJRchgYH11Qqlb6jjz66ugdIGo0JaefOnZnp06fPyOQyjh7gPzpjDMgZfTYQ9qmWjPPD+SeLxeKuBQsW7Ov1mZmDfD7fPm/eEdOVUmSMYe+4VRdxa3yWdXVcHMW8ZV3f6qwKhsV8UZM9W7w0GZzilECAosaZ0n4WnmTPRexg713AaN0s/uqRSGIZi5NCidbRaGwygwMJWI37Fy2bWOjuZrF0aZIGMEfUwbmjKYvIuQBirBL4nrGoWgFtdM0MTjBDknMHEf7iUqAgLAPGIh4lIR1EUJFFv9JeLWWUaM1Eu/PGM3mhAn5hHR/RI5rdMXqYBBnyx5h4FUunVeGbd0imVJRgB2V9nx5KoGprTbrRoFitEqBYm1vft0xVXqgiVSMTWLe4Dz39'
'~$b64_logo_siyah += 'J8rzf2tiMwPAVqCb4JGWSRUXRLi5EuDDJNRkZmMIJNkrmdT7OzyiNk9SjYk1sukMrr76i3zWW/8RkydOQqVaBkHja1//ElaueAiD/UPIpFJecJh9G63mwuUWYo+6M24exmSJBI2gCnvaMfnZkqsE4WdoCX0k2epQgnYjByyxDGjrGYoeWGKsR4dSA2qylkITnpRArCOoQOKLV1+NIAwRRTGUkigUiuhe3ONRV6KWcJN2bCAEhmLCG6fFePtMi0rs+NT15OY5cuyFkAWsEFBaizVD46b8Hhgc0Z5k5uDH/7Jo0hmXfv4j2db2aUZrZ2Jam0mZ2i2VJDZhBDRrVkrR0OBA6cH7ly+ZOXPamuOOO/EZs2EDTxs3zj6zj5tpzpw5jNWrgSOOAFav9qvJ'
'~$b64_logo_siyah += 'EXjmmWcIAIIgIADI5/PtYSrVycy7oyjipJLx4A0v7twACvEHaa0lIQQymXSbJOrI5/Od2wcHc0dNnz4zFYbtbNkwWCS0TEFOnd+hFk09ZwHY1b9rvbXx4PjxbYV16/T0iRPHzwyCQGitHbbWepM272wgQOw2Ada31g36+nY9mcvlhh0w8fnzsaTC+trXvhYed9xxB4dhKIzWmgRR4lwOdvqrQtbdDwDIWMdmYGDgkdbW1iF4AOve6AH3339/RqlUe1try3R/n1DtC8cJoKFO0TDWQEghi/nS7k1Pb107fc7UygjllWWwS7o4rOZxUtJMaawK9lotuI9NRQZ59rJT+0K1vZKCLE4Vat90gMbqNPkOWg/UwFKImpcaYyKPkmawR2hjYcmNslNo1Nbb'
'~$b64_logo_siyah += 'Q2ePCCY2NUqA2B+NoTEZpCRkReOO9/yOto6WHsBgWgxgSRe3VIfxdSHRYSwiD2WrawN59h0l910dJL03/79GEJL3aQJXjTv/F+oS+PvMCCCoaPSllbwRYHqhhL3Hx9vDAGiY+n+ZoWCcH29yQ4eVgS65Dr07DqKjrgP0YgbFAkKCvC9aUmuRgxU01v7MFtYwUkEKW7Ztwmc/040bb/4RtI1RqcaYNWsWrr3u+3jvu86DCkMgjv2X3rrqyX99Bden2ob9PI3gtWeoJkyXlJOczMsa7tTERpa4bu4jk3ao/1nL5AVwvb4knEBzgvXiBhh5bYNPjHKxgK986atYcMICVKsVAAJKhfjud7+BVatWoiXXhljrOpzeN+I0JFLCovsoDSUltCeENxbujdsc'
'~$b64_logo_siyah += 'ZjApwED1Tux5stDQniRmRu+iCalXXXXzWWOnzniTMSaWSjk1SGOSpr+XvfTbMCnYWgtiWLZWrXp45e35gaHlRx33uqemTp1afbkWFmaurluzZmO5XN5crVbjbDarrLF1nf8ERcl1Uy0PWCJjDGcz2bYgFU4qFArHEBGP7Rg7F0AaBF2jyTMl0JSaeLOHy1OlWuWdO3ZsSKfDvoGBAQqEGN/e3n4I0GDhJTASA+IuSmIvIweHBvNbtm1ZO3Xq1Oo++G+AJ2Bns9lx7e0dhzWWA/U5Xx1tTJ6FLaQQUTnavnPHtienpKYUqIFIsGf09fWFY8d2TMy15CYZN7ykxhuFarOFGsnIChIiP1xcu3l938YTX/Oa4dpMyM9bfpzn2cyYr93+8YWtYxJXaotH'
'~$b64_logo_siyah += 'zjsJa8/7bV0g4pU5fyPTvXBdGsL5tu2psbmPZK4ig6plPAgAR0wAdyXWNrR/uaj9ZBKBBpDISOXXkSU7e+kv3s8x7lGrMwMiNogZ+HYCVBnNrKy3C6Knh8yNZ/JVGYVjKwYVeCse2ksnoVHhZjRqN/V71C+/o1TIYQaHCqJs8OVFv6HtS7pYvhA9ROwlwfITlds3roh/8fDekU29DICCIPN9smqzggoUKasQQHIAaUMoKNdAZgkBCYJysA4WgAV0bNCZmYBbb/kpfrbkF8jmciAhUalU8I9v+kd8pvtT2L1rN6QKwLVKiWE8JN+AXPLhZLbm/NUiBiJmR7wGEDMjtkTa+vRLwiMgHTm7ahgOgOKQlRoCkQUi6/VjGl4/SZDWtzhtolHDXGOASRWg'
'~$b64_logo_siyah += 'WBzGpZdcho9+9CMol4tgBlKpECtXPoyrv/BltLV0gMg57gmimlCuIEKhYnH57ApOnihQiQyU3HPuwvXOOBETQcZGFqLc2BsBbiR389IbFqfGnnrFodPmn3CFCkJfjlhKljuZADvqJrVsjQcgKKXWrVt33+pVD98w9+iDnzz00EOr+1jAX0xyIyLidGvr1lKpsjaO44IQHhNLBCkBAcGoka2d7RJ5uD4RWaVUJpNKzyoWizPT6fTR7WPaj/SvLpJRpfXKKOQ/I0Gua6eUEuVSafdA365ns9n2vi1btnR2jB17cDqdnm5HJAiXKAXzSIFpn/Pyw/l1g4ODW8aNG1fYx/yNAODZZ59NHTT5oEPS6fDIZP7mNlFc46EnFZSwooa4K+bza9etXbt59qtn'
'~$b64_logo_siyah += 'V/feenKd2+3rtqc7O8fNS6fTLY7TzXWNCMuUENZ5Dwe5vm27Vg0OFPreeN7R5eR7nuiXMvCaUKINnv82mtaRdPqZv6cesvvRQf3bz9+6nXrM7PSUebCYa4xXUNlP4iByRqEgPIPIGYUuaqgcCC/hfDlRdARxwjOq37r0QlXa3pKcf5iMgjTA9RfcSfeOtnrr9hJnPz6T50nCP0duBqv2PC7ezzES9n3P0F5QkqO7TNChRFg2uNeU8e3ubhajabfuV5B33yCWLrGueP8OgvpXSSkhWFrJiiUUS0hIKKdNCfenWrKjwEvruiSRUTl87MMfx7rn1iGTToNAKJdL9JGPfgSXXPEBbN+1A0I4sbkEmp0kFV2D/Aun8wPhfg+na2jgrGtidjNNz18j9yvV'
'~$b64_logo_siyah += 'VE00ez4bA5FlT9wGtKcA1FwCfEvUulGiQ4wmrT5nAYN8vh+Lut6Fb337m6hGbt1QSqG/fwAXX3wpCsUChJQeDi9qo2ABi3JkMKc9xmeOMogjP8PkWv/UCe9SvZizzFYGEEaon7V/eesz3A1BPZ5f/9BDQf/ypeOOPuvdH8u2dczWsdYAhDVuEbWJgLIzvmRJMvmKsxBCFQr5bSvvu+/LUyZ2rDr55DP799V+e1FtIZ8I2tvbd0dRZWu1Uu2nBs5a7ZYUeH6f21e8YRBIpYKDhoaGZmZzuQW5XG4Ks2dPNggB2saKVwDWvQHlh/PPDhaLz82aNWuoXChPGTdhwrxUKtXGzIbJWfMkVWA9pfnhg09Aw4ODT3Ic7zj66CRB7H3+tmPtjuyEyROOSKfS'
'~$b64_logo_siyah += 'E40x1s0uajqa9S+VcZ6I1mtSDg0NPblz27Zdc+bMiff2+slMvMR6TEdH+5HkEjjVtWDrM+Gk+JPOLEJWypXK+jVbHm5rHztARJaxp7YlTqUD287IqrN9vOeV3paskZwp/IdQIeW9lve/2DqEKAO4933LqOKEiokX1RP5MPYBkNjX4r+3B0b5/FH8mFECYdVgHafxGQbT4lEhWpmOeAK0pIslM74eCLRbp+BAB3I+o/m30ed/l6w9wCdvEV32vmVUqUMMX1yCe4En9loAYnxMNwiWdytKh5JCoyiAoIAFBxAc+ASnIHxFR+xdB+B8IsMgwIatG3HZB/4JURRBCDfHq0YV+sa3v46LL3o/dg/1ATLRf/GbHQ8pN94vPKm06kmLoK2D8tdUR/y/G5Jk'
'~$b64_logo_siyah += 'SRKEgFQSEIK0ZdJeoSS29Yf28lJ1rRbUj4PrC65SCkPD/TjrrLNxw40/9Og4AlhACYUrrrgSDz/8IHKZjJPlAtcWdPaSXwyDrx0XY2zATquSMEJ2N+mECvK2KgQRGVkpB+1fA7jO62Gmmz/zrszRH/j0W8ZMOfgdWmsNsLDWAyZs0raTkB5BCThjWssWxhh+6onV123btu3hs9990Ta3Vr/8/KQpU6bEpVKpP9a6r/Ges8bCwjwPOM0J748ZQgrKZDNtg/27c+M7OyeHYah8FVrrOVCipGJr87uaMuzAQP/TSqkdlUolJEXjJk+cPNtx5mopFQSCokQqnd1w3DAzIHUcl3fs2PlUti01TER2X+1JZpaD8WB7Z2fnfBWoGle+1oZt+HCdgg+DQGSM'
'~$b64_logo_siyah += '4V39u1ZWiPJEjaqXI/FFv/rVr8Jx49rGt+ZaZvkvPAl4VwoBqlnj+P+00ZBKUmG4tPnJh599dtqcCUONbdlFvbC3vJk7wM4eZzSWL+xdqQ2wPS3x2IEAGf4WsS+h4hdafNmpBI5I4F31Jz8wGimSF3qPl/rvSXIThICByDAuv+A22o1ujEopxSuUmHIeF6QU3rgvVOhLSVgvIrQX6taGcdGFd6Qe5W4WPaOUGnuxpTUD3ViBFXGKMx9WSBclQqEQsoKr0lxSk06dgx1iz1X5wiU7ON3BMdmx+O0f78QHr/gQgjD0ChgSJjZ03Q++i/e//2IMFfohpPAajoKYBDETMYuayLFmhrYOTJK0Fw0I2gJVyyhbRinW6BsewK78APrzgzQwPETlcgUgx4/T'
'~$b64_logo_siyah += '1j/YtTdNLfn4bTv5DoJPTAQH9c4XhvC2t52Dn/z0VoRh6Np+BGSyGXzms5/FT396K1pyrahGVVhrvPWMu98CIlQi4MpDLd4y2aAUMYTyoiiyltNBEkwJb5lhlISMrLx57Df7HuVuiKRl8sw3PxiOf8OZB089/ITLVRAq19GkWnauC2q5T99I68wwmY1SSu7Yvv23y3//x9tPPv30HT6xvdzJjQFg2rRpleHh4Z3FYmkLGsT5rWVY09C28xVJrcrzX7GWlta0MUZMmjSpfW9ff/aoVDceA4QQDCIRRVFx1+7d6zo6OnYPVioIw7C9pdXLZwlK9C1BgtiSI7sLEgy4Y5NCilKptG3z1s3rOjomDe3vRO+9994wm822JfY7ydkTAULKmop1UqvDgqWU'
'~$b64_logo_siyah += 'olQp9a1fv/HxM888s7q/Dee6devUzJkzZ2RzmYlGO0hI0oSW/t5stFPyaRq7dvSv2/DEth0nHlxvf3bDqdlbg7nMduZo7XEIsMr16FYtuoN2elfqVyTAhL09zpLXczsxjkk87l4ogSdIRAROfzIB0NQSucWScoydUiDEfjhtjL8o8MYC0IFESIR8rPV7L7iT7vRmr6MClnT1wt78Jp4hGJ+PDcyeG5y/YlJzMC/ApBRSROiPDc45/w7qHe35vJgER93obvj5Hgt0yafie1YGHP5bSFkFVkZYCcGSG+dvNWsdX72RT3QECVhgbG4irrn+OnR/uodSqVRNySGONK6//jp89KMfx1BhGLE2ECrwMzCCJce0Y3LzOOuvik6qLz9biw2jGseAILzlH9+M'
'~$b64_logo_siyah += 'd5zThbef8w68693vwqtOPBHGWMDP55hETXIrAZtoZv/6XBORJkEw1qBQHMYlF1+Cf//3WxEGAYzRMEYjlUrjW9/6Lj7/+c8hl83BettdRy9w09VAEPJG4aQJBv/3aIMoZmdWhHojncnl1QYPNisIItJypxS5z3Ej5oRZ/Pqz38qccM4V7w9zbfONMRVHO/AiMJY5eVhYtsbhla21WikVFAr5jcvuuuubh8yYse74448v8V/+Zh4qlQobPSjGOvoZW3esltla9uxp9uTqJOHadCYtU5m06hw3LotEjb6um+IobJxcbmajjZVSolqp7Ni9u2/9tI6ObdvWrWsbO3bs+FQ61WmtjaV0BgS+amIAbOCOwb+mAWAHhwbW7dq1a+Ohhx464BMi763CWrly'
'~$b64_logo_siyah += 'pZw+ffqEbDY7xRhjBUlXW3pGIDNby04bxleCBoAdGhh69smHn9x02mmnmX2PMpnWr1+vJk2aMidMZSRbaGMNrNXOC90rovlzsWBYAlljLPq27HxscEupf/675ke19WShWwsMm6OVFAHcGDtpVuz94emgrrI29wAegv8KjcXeHqcMzAEwlRNG1l7O0Y/5XdJwzJ3lF9xOG7lBFopA3N3N4rw7aRsIHxSOo5UkOZN439WnbO6avcD15H09apK3NNIXz3MQVVohZRkrLeP1F94V/MeBkLoX+yqPDf5VSUyyDdem9v7Y98Mvl7XrNtrHHp5/NdJ7KKECiSA2uMtoLLzgt3T7gZLUDzTBcQ967Mgk12uALnlENO7LZOk/FKdSDKUJ0lVsFEBR4NqUrHzb'
'~$b64_logo_siyah += '0j0U3N9LBBBGYUJuCq7+v1/FF7/wNaRSKVjrVAvjahVf+coXcfOPb0JbexsGhgYhlTMI9RN5x3vyiEcHBiFyYBR2UHy20EYjTIX4zne/g96fLcF//KwXt9x6Cy6/8nJUKhGUCmuroptP1T+BRGrMesBBoAIUisMIQ4Xvf+/7uOa6a6AC5dqNxiKVSuOaa67DVR/6EHLZdq+Zksx1/IUnQoklpqYNbjpRI6cINYJUbYXeo+xxmcqqADIi+cXstQMb0eVmb0SExYsX4+xf/fzo9qmzLhKCSEiZEVIESiklA6VUGMggDKQKlBRSSCGl8BFWK9Xi44+u+tqmDRsePes97+nH/h3BXxagyaRJk/rXPPnk3YODg5uDIEhJKZUM6seqgkBKJd2xCvdQSikA'
'~$b64_logo_siyah += 'oqUllz3kkFntra2t7QACIUQo3T9LFTz/QYICACKfH1q1e/fg0x2t0+LBwUE5c/r0Wel0Oi2lDAARSCmVEEL59xNSCiGVlP51QwBicHDwYebqlob52POHGUS444477OxDZh+STqenSCmFkEJJJYVUSghAKqVkEARSKSWlklKFyh3jUP6h+1fdP7i/amDpUsi2tjY1rnPs0UKAVCjD5LWEP3AAUgghpZTJdQirlWq0fUP/QxOmtQ653OpuuURLUEKerFxVExAQCEBJp4YnJdUfwj2UANKRBVjK3ze2AF/J8zcSODElkQFDPu8c/UMQlHTouFBJCOvdA/YE0PT0kO3uZnH+HfQTo/GW2OBhJRCmFUIlnQee98ZTAu5XSSPfq/ae8D+z54Pqvyd/XEpC'
'~$b64_logo_siyah += 'pRSCtEJABBFbPFI1+KDROPW8O+jBA0kGScvv5jP4bCKcrw2sEEjv5TiSz71+PwhIlVwvAUm0j3NoeEh/Dsk1VgIqkM601p+PiQ3ujy3OO/cOnHH+XfT4i0luwCi01xJ/gPdmvzY5QHhsT+nK3yzBErkIi0wyj+sFMC9+46UyNIcAOC7mqCoZASBhYbw3mIWBdtuQmloF+WrJgi3QkevgxZ/6V8SVCj7T8ykYYxDHGrZawXvOfTcWnHAcrrryI/jt7+5Ca6YVmXQKWmsY1uS9y9wczyejum9DfQ4znB+G1hrlchmtra0olYowNeucmqK9V2Hn2hWQghzSsxwhiot4wxveiC998Wocc+yxiOOolnDTmQy+8Y1v4iMf+Siy6RwEkVeqSIp8hhQOHBMa'
'~$b64_logo_siyah += 'g5tPrGJ2B6FctZDeLo0MiGSN81yb0zDDhAJhJRb3DbRP+C53bxboqc87Fi/u4c339FaqxeGHWMicdWZ3iokEW/bW605TWXh1XwKhXCk9/fSjq26+//4/3XvOq/9hp9/1/8UiqXguvPDC4c9//vMPLl++/KoFC459TzbTcgjDBg68yNJ1Fj0FXwg2xsAax+Pq79/1h8mTJsflcmm81prZsvIUECfgJgTBOV2zYTbMVlYrlc2rVjz8rfb29qcffObBvKxUtgdBalW5XD5ca83MrAgQzKwYEN4pm4jIEpFWStHAwMA9j6185Jb58xdsaZiP7XVRz2QyenB48Lnh4fwKZputAQ79zeLdDthay0QwUio7PDi8bNWKB6+54oor9P4+h9NOg73jjky1Wqku'
'~$b64_logo_siyah += 'K5XKM7WOwczKA3JdP9IyrGVitsIR5UW06bntNz/68HMPnPOJ00rfuqOntm1a1EvmB2/d2YoIB1U1thBQAUFYrmkskAdL1v3dGJqc7cla2Benc/hXnb/11oSK50YWm5lQ9HAmYbkux5pURb4AEMUYDBP9YV8JPHG9Pvcu+q9rFvDvWibgzVWD17PFURAYT867MHEBoAaqsN2DHL4v5KFI0IoExBqoglHUwLNMWCUIy0s78cClKyiuISF7RpsMmKgHfM1bOMsx3sXAU540mrLsbY2pYd/doKDkcWqJ9gUa2FbPQ1cmo2y4JlainGc1IwJQJKBUJawjxsOKcM977qRHku/VgZ3PXlopL/QzDMZZkxdnDu4/8odW4+bvmK7bu/FH1YPTPQKpWwA99ujg'
'~$b64_logo_siyah += 'rCMiLv/RIhoL0gwiYWFgvKmr9Q/D2qveGTBbl+AEA8KCiLG7uBPnn3cevvWdryPX2oJKpQIiIJVKI4oi/OC6H+HrX/kG1q5fi1w6AxkoWGscgKJGPOQRQrtax2hpacHy5X/CYfMOR7lcRiaTwQ9/+CNcdNHFaGsdA63jmqp9smpJ4Yb2URyjXC5g2kEz8KlPfxIXX3QRhCRUKxUIISmVTjMAfOpfPoUvXP0FZNI5CKG8Yn4DTd2BJFCIGTe/qoL3zmaUI4NANPD0CM46R7nbpMG1BgDFkUgvzF1XfrAROZl8eXoXHZQ24+aNk2OmthZJhmG2NdQiJSmUJERIrJSgMCRjBEkRaBY2Wr9mTV9bixz4h7MuKB9//PHxX3Uuwiy+9KUv5Xbs2DFm5syZ'
'~$b64_logo_siyah += 'YwGkJLOSKamEFUqmpBAiZBtFZMhYrQEhrC6X450dHR2iWi1mARVorQMrBCmtIcKQpJSQLNkKy1prY63lqFAYmDwjs3HRoisLALBkyRK5Zcvq1lSqfSwikY2JgtDppwVxHNdcdsgYK8JQh0D1sac375h15imDV73pTdVRnBt9c/E3W9Od6SkQaI91HFBAgZRSSClrlUAcWw5DGSGK8g/fu3rjm49/c+FNV70peqH555IlLO+5Z3Fu1qxp00OyLZZZGeN8JYgM6SqEjQxpbWC0srpYHt74+KaNZ1z2moFFixZFe77eNQs4UOMxJq3c+2YUeHcJnA3ApRiUDSEqGpRWYF0GqzRspMC5QehFy6iAv5O45c3cUShAtrS4hTmI3ToYB+CgCjuc9fKdJYiW'
'~$b64_logo_siyah += 'FERZQl/8S8q/MEjj+VXGTW/gnAwRJu9RNqBWAHkAKu3eZwhAuz+OslPuQ0a6z2AIQGhAKgOqaFBaQpsIUXoMKnu+15Iull29DvVwoNdkSRfLgYGBlo64wwwEkC0pCF2BUBlQoEEVA0pLcB5A8vlHEjyuChsH4KoCpzQIAlIZ0EAAkVbginbnCwDlGDa5ZwAAg0AR0MFcVC+9luK9X0/YlyLCPap+eTe6RQ967MVYckynHPurQdrx9mv0ex8YmeS6JNBrjpJnncMU/YehyDAMWbZkyIDJgqFdumPtkhoZMBnnJcYMFu7PQgrsLOzEKSeejB/c8H3MmTsHURQ5uXIpoZTCtm3bce33r8OPbvgRNmxcB4EA2UwWQhK00bAN/T3hTTdzLRn8+c9/xqGH'
'~$b64_logo_siyah += 'zqkluGuuvQ6XXXoJWnLtMMZACAkhBaSQYGYUSwVoXcWM6TNx3vnn4fLLLsWUqVMRVas+IQLZbAt27NiBSy+5HP/5y18gk87VQA+ExGLGzd2kAAoR4+qjqvjEkRaViKEkuyEb1x3/vM8Jk6gJIpkgQFjS8nO5H5rP7s0SJ9kqPf7Tz4ZtaJNPVqwIhzM0lC5Se1uOh4bTNG4csAsAdgHtbRWOKm089bjj4iOPPDL6mwIAmGVv770hsFkCQBiGiepJ7R7t7ASiqJUBoL29vbxz504OwzCb/FwqlSIAaGlpcR/+bve8qDXiKIp43rx5kT/POjCVCE8//XRq3bp1amhoiJL3bYwoiri9vZ1bh4bsSV1d1QOpcIkIv/71r1NSSlUul0U+n6dSqUToADrQ'
'~$b64_logo_siyah += 'gWKxSLlcjltaWlhrrc8666zKgbw+M9PSpUtTO3dChcNDlE/lCf0AxgLodz9TrbhrZkrCXLL4rPJfAhXbjHpFtMS3MRf9hbU4l3SxTKxqXmoieCVEcj44DXZ/5rYve4IDgC4skb1YZD4mf/O5NMZctYkef+ON+pL7loDlIrgPciEWqmVYpheocz5qRfUrEVdiy1pYWDKIweQalZY0LLtqDsI6OSVilwTJVXRSCQzlBzF+Qic+/+XP4dzz3+MXmxjMjFQqBABs3boFv7jtNtx6y0/w8MpHUK64jaSUAVJBCioIvJmzRSabwvI/L8ecObNRKhaRzeXwve9fgysuvwyZdM7V3NYi0hpgi7a2dsw74nC8c1EXurq6MHXq1GTBAzMjCAIIIXDHHXfiQ1d9'
'~$b64_logo_siyah += 'GE+vedKplMS6llgbZeMFAYUK45PzInzh6BjlCFDKy25RA7rR94BYJsbWZELJYVmLB3bwtIUzZ26I0ON+5OXsHAJ/s/bS3/K9m7EHmu7FfYB/P4vriznHF3t+L/Z6jm7hfnmv+V/qWP8W53LACQ5g6gZoGy5NTxIXr5AinLwlfd9bry1cdndjJdeFLtmLXrMgOHuxge6OuaKtwyFK25jgYHxiS5KacVYeflpnYSGlQCUqoxQX8M53vgP/p+dTOHTuXABApVKG1hqZdAZSKcRxjJUrV+I3v/kN7vrtb7F23Trs3tUPZqC9bYzjNQUC9yy/G3PmzKknuO9dgyuuuAypVAZRVMWECRMwf/6ROOU1p+CMM9+I445dgCAMoLWB1jGEEFBKQQiBDRs24Oqr'
'~$b64_logo_siyah += 'v4gfXX8DiAiZTAZRHDsqgBcL9kMcAIxilfHJI2J8YX6MqnYzPpLkElwDMbdG35JuF6MEkwXliyK7cOz1xUf3bE2+DJ/vK2lxOtBjpgP6Dr+09+W/8HnxX/G6NaMZ/+3jgDJ2YjPxUfmr08bxob/TqjK4PXjiHd8pvnvp3pLcCertH4yp8jWNSBiONcDSkoEhA2YNQ9pPKQ0sa9+udJWcZZcEhRQQgjBcGMKE8eNx8eUX4qLL3odJkye79ku14vzLpYQKAgBAqTCMbdt3YO3adVi7bh3+39e/iW3btiObzeDue5Zh9uxZqFQqSKfTuPba63DppZdASYXPfvazuODCCzF58iQE/rW01ogj173LZB1OYHBwENdddx2+8Y1vY8uWzehoGwMQIY7jGlcr'
'~$b64_logo_siyah += '4W0pr5JSji2+clSEjx7JqFRN3e+OGCTqihvMbqScTJ+JYAIpwoKW7x3z4/jWfbYmm9GMZjSjGSPigIjePSC7BCy/as5ampebv5jV7Z3j47k//3D6tnf14HTd7cluvZ4+8KD+2TcDCrsUssMB5QKJUCsOoWwAiRCKQ0cTYAVBCgRVI4MTJKRQNb3EMW0dKBaKWPyv/4bXnHQ6/u1fv4DnnnsOqVQa6XQaIEKxkEdheBBSBZh18CF4wxvfiEsvvRRjxoxBqVgeYTdTIxILAUEhhAgwf/58TJ8+DaVyBYV8AaVSCdZaZLJZZLJZbN++Hd/9zvew8NTT8fGPfwL9u/rRMWasoxYY00BEdq8fCkKFJaxl3PDqCB+dz6hExnHdCDUIEhNAkpw6t7OgS1RL'
'~$b64_logo_siyah += 'dDpAWDD01WZya0YzmtGMv2CCA4BFgO0Giy1T7v7csNz0+3Q8pqPdzrrlY+m7PukIkMRdWCKBXrMQC9WD0S9+kePsWwJObwqQDSVCLRGwZKd2Ill5rpzjxRFLL+klAFtnF8axA3R0tHZg25Yd+Gz3Yiz8h9fj4osuwW9+/V8YHhpGrqUVLW1jkEpnoK1FsVhEoZBHtVpBbKqIoqp7ncYSlghKhlAqQKlUdAktFaKltQXZbBZaa/xp+XJcddWH8JqTF+J/X3kVnn5qDdrbxkJKgagaOxudxBXAZTcoYgxGwHgZ45enlHHBHI1KVTuHQHJtSRKAEI6rPsI3jwFi0qkAqZIR//Vs2vwLd0PgFSyB1IxmNKMZr7RQB/4UYqCbbtzQU/lE+2EXB8WWu8Oo'
'~$b64_logo_siyah += 'fWqHnPWFT6g/z1uhb/jfvVg05FuWZiEWqmX63//0qlTXQmnC6xQFr6uiYJjZSIZkYkdXojrti2ukj/q4gNn5eVltkQ7TyGWyGB7I4/of/gg33nAT5s6di9NOX4jTTz8Nxy44FgdNnYpcLucPGQAsjNXQumYUU0twibJKS2srhBDo29mHxx5fjXvuXobf/+4PeGTVI4iiCNlUK9rb26G1RhRV3XP3QHok5lnDFeD0iTGuP76Kg1stSmUgkMlbcy0XOiHlxP3Zmw0xdFogFRnx5LDOXHj8DcWYu50MZfOWbUYzmtGMUWarF/vEhOz9ydSdb2zVk29nkzGKsumy2LlqG62+/Fr93nsBh77sw3doGZbpLnSHm4KnPxOj8i8akYptJQYxMYxg0tAUw5CG'
'~$b64_logo_siyah += 'Ye3mdF5O2UKDScN6AArDIvE1EcIlhWq1gkhHkEJi/IROHHLIwZh72FzMPXwuvvfd72P9+nVobWvDn5f/CfOOmDeCB3fpxVeibUwrTj3lZBhrsWrVo9i8ZROsdWjIVJBGEIY1IaiE4VhTbheO4agIKGhGHFt8aG6Mq+dHSIFRZCeXUFO296xHgrOKhUDNzsQymZTgMILc0G/kP075cfTkAYBKmtGMZjSjGS81wbkk5ygCn0zdfsWYeNZ3tA1KQoRZLYYqw7T1S3e33vTVB/pvGQaAS3BJcC2u1QD4lNS5r61w6WoLfYLmCIbjyCIWhmKyZChG7FRP4Lhxlg0YMQwin+ScuAIJ5xfGVOfHMVtUqhVUKhXEcOCQlkwrjLVIZwL8+c/Lcdjhc1EuFpHJ'
'~$b64_logo_siyah += '5fD9a67F5Zddhs6xE1HMF8CWEaRCCOEMW40xMNa6tqlIKjYPbPU8NymcQMhQBZiSjfHlIyO8Z6ZGHDupAiHqrce6D6v/AGTNqBwM6JSkVMxYU+Hg7LYbo6eWdEEuas7dmtGMZjTjgEO+lCf3ooeXgOVVZu4DxwdvzWe47S2wqBCHIodxr52qZ7/1CPUPZuoYWnNr+dYyg+l+9Kf+YH7w7FHm9TcZVdnIwHRFwVQGCRDF5ETNichZiiTaUnWKhmNBu79tUB1hC2ONA3vAQgYSmVQG2XQLhHCnGYYBLr74/egc1wmjY6ggxH3334//+s2vEaoQQaAQhAGEJ2azsaiZmPjkVmsSCtfYDARQjAllTXjvYRFuWVDBKWMNKrE/fide4+QXk6P33DiXwJHI'
'~$b64_logo_siyah += 'cOm0oFQEeqpswze33xQ9w12QRzaTWzOa0YxmvKh4yc67i0BmCVheHZ3xtUqw43JS5ZAQC22jYouecsRke9z3Z+TP/dOl2W+eTyBxB75VBUCtOEX/udp73eRo0skpUh9MIVyXQjYVUBhIhFZxYBQrlokzAUuHuCRZbw164T0S0sHyEzMYD7HX1iA2MZiNH2A1zPRopCm8sQbVKEIUR9DGsHU5CYl3F410dYYi16ocLDEO7TT42dti3PyqCg4ii1LkBO4cSpLYWmfbMtKc3ZlWO318itOEVGTxREkHbxpzU/W5JmKyGc1oRjNeWqiX40WSJLeoSt/vTv+2P8WTrxcctFhE5UDnxDg6/KhhpG+8Mvuji4ji7wy03P3rm3csKgLA7bi2hCq+9absBb39'
'~$b64_logo_siyah += 'eve7CeLdxHKBJSFi16aM2LlICGZBgiWx8F7p5IxTwa4SIggPTBEQ5FwEnEaldm1GydDG5QyvpO7NSRNxZqedy9440xmLCrC1NcK2JCC2jHwRGJ8z+MxCg396lUX7kEVpmwUpN4vzhSYzJ/oALuuS8GyFuohynJKcrhp6qAB+27hbqpubya0ZzWhGM14hCW5EkqvQkv+TvntHJu74aWjTE2OqVARk3KqnggydqmXh1LFDr3vskszxv9DhrtvyQ//2aC9gflO6cTuAr1+AC773lOw7JZbR+UT0ZsHoMCyhKXaGjc5Dy9l2uRoIjhvtXBe5RhS3Pok5F2ttIsSaEEXVhrotURkB4BNl4tJdbygyhCAEUiA2jHwFaAmADxxn8PGTNGZ3GugNQGXIQoW+'
'~$b64_logo_siyah += 'k0rEI5Rnar/1OEhXzVlYQirkdCWm5X0mvWjGT8pbm8mtGc1oRjNeYQkuSXLd+KPqqZy67DPBf74uzRNvDLh9QYVVNRRWjqHx0ZA2iEHz0yo9v1IJP96e+uKKC1FaGquBP1LLpsdu3HFjHwzugsFdJ008aUKlQKdHRpzJLE6yLA5mkqEzJvZVlSCbkKYTD4qEZiBIgtkZ0wo/brSGR1Rw9ZGa9AkSYGvJElh6m5yIBYoVQi6wePe8CB893mLBIQyULCrPMmSZIRXARJx4crI3o6lBUsi5sXqfNyMJYSCAQkTf21zgTxz+y3LeoyWbya0ZzWhGM16G+IuIayYUgv899r1ts9Tp17Ziyju3983XFmUr1DYxjD6bt3m2gLTCKI0SqtjNGqV1WuZXxyg9'
'~$b64_logo_siyah += 'TYF+Vqrqk9m2/Ka2li3ljUU9ZncBhxW1Pb5q9DFW2NmaxRRtRSZmJsOaGAYGNQPj2kwumb1ZNpg1ZzYymRQYjHQqhR19O7Fx/SZnWGr9c42BYYuKIcBKTGxlnD0buPToGMdNdfmnOsSgnQwR+6To1f9rTgCJm0CiWAL30gyYtKRUldFXEvTPY2+2NwFAkwrQjGY0oxl/BwkOqOtWkgSWv+t1/1zadnzPM4+ekdmw65AqYbuMg3Wo2iJXOOKYCqhyQRhEylAVGjFYGlSoAE2ViqFKqYJiXttokIUpQVgFoTs0m/ElozNljqShmDQiGI7rttiJ86OvqKyJUawUnIuBj1Cl0ZrLgQgwllGKGdWyBhDjmAkG7z0cOOdwi0M62GlnVSzsEECDdTPUxOOG'
'~$b64_logo_siyah += 'JTf+0b19AuNhGLagVICgoml53gbvn/DTaA13QaLXGR82b8dmNKMZzfg7SHBuTU/gFcQPfLzj5MzgjO/ktx5zzAMr3xBv3jqZi+gXVQzAyt2kaRgxVxBTZFlYGDKIEIkYsYi5SlVbRoRqzTbVsoFGla2IrKaYNEXQFMElOe1sjQmA8HM4dnM5kAOegJ05qqUABgEMKeQUMLu1itdMquDMGTFOmQLkMgZgQgSAIgJ2M7jEIIn6SA3kpLokmEa4k9bgJCYUSMWWbNXie8V+/sTku1DkhVC0DLp5GzajGc1oxt9ZgkvijwsXqtOX3a3Pbj9/zNXn/Pr/dWbiC3ZvnYM/r3519dGt08W2IkQeRSKUkSWGCiJYUUWMGFVUuYoKYmjEHHHMGv4/YmIyHEGT'
'~$b64_logo_siyah += 'RoQKNFVhKIJl7cSKBUDk2pQWFrG1qGqNchy5BAeLtpTCMZNCnDJT4IzpMY6fUkWmRQCxgS0zYsMQFuAhAQwzwwIkmGrq/wSQTDJZ3c8dDGbAgihISVDFYGWVxCfG3Gp+BzRbks1oRjOa8d8iwQHAkq4uuai31wBp/OyYU95x/NwVn57e2X/McCGDZ/qmRk/unC42Dk8QuwenY/dgO/rjiAsYQIw8GSoDZGApAkjDCg2NCJYsNEfQFKPKJcRINFCs48DBwjDDsgERI6ssxqRjTGuJcMQ4gxMmMl413uCwcYwgTQALWGFhXNKCUAAPAWY7AxWwqwa9ULKv3dgjN0lQMmtjMKxghIECKkYMxIyvr9huv376MhS4G+IvYFbajGY0oxnN+FslOKDWsCMi'
'~$b64_logo_siyah += 'WIBb7jr1VZccedDTl07qHD4UaQACcdG0Ynd/p1i7sxXP7khj66DC9pLAUDWgyEgUqgolAxRtBWUTIUIVMbnUpgKNVGiQUlWMCSO0ZSw6MxpTMhpHjmPM6TSY0UnoSDFSKQNYA5SAqOqyjQwAkSY4shvAgwAPWWYDsCSwceh/8gkQwrsduDOzELASSEkBVGMaAOHWnTF/Y9rP8QwANCkAzWhGM5rx3zTB1as5yEX/AQMGrsC3Wy4/58vnTe4c/KfO1soREFUghgac36nWIG0BSIKWCuVYoVgWVIqBSuzUSixcwmlNAW1pi1xgkJMGyuWgeij30EK657AFG4aoevFjCZABkCegwGAmcABm66eJmmogSZbsrG7A1jIggFApILK0zhD9qEL2prG3YkOS'
'~$b64_logo_siyah += '2JpAkmY0oxnN+B+Q4JL35i6IpKK5BN3ZT5//g3e0pYc/EKL6mqw0KGlmtogCwVAhpFCCQAwYJje9aph5Cfj/uTRijYU2DG3hSi4ByJAhQ4CUgCTAWgvLfhxXdBUbygSyDHLJkF2VxjUwiZdGtgS2AAWBYgEAZU3PMtF3drO9aXov+muJbR64OWtrRjOa0Yz/WQkOPkURGhIdwOKJd055/djs8Lm5VHRmS8aMBwHGEBM4tobBlskaEmAQCQZJSnIYrLe0ATwARKCmikUCIEkQimCVyzlcAMxugIcBGIBUzZuO4U1JWYCZYMlx22RAjjVeYS4w0wMVpp8XYP99RGJbAkvUrNia0YxmNON/bILbM9GJXpjEP2bVe6ccdFBu6E2ZlD5bKnNyKO0YwAIx'
'~$b64_logo_siyah += 'IzZkYNkKV70RiIgs10ul2pxsxIm6HqMF2wiEYTDlXQVnnaWNo8w5BCQEASRIKMkq8V2oMkUMPBQz/Sq29ledP8Pq2jk0W5HNaEYzmtFMcPs7piVdEF0jWnuEDe9rO6QtrJwupHmDhH21Yp6ZCuEMfxiABYxhywKGyZkFkASkIlgBwDBsBbDDAIYARB4sogAikHU6JEIBRAI1NZLIcgyBjVbQSg1aXpF2+R8NHk482pLE3ExszWhGM5rRTHCjr+oYhEUQ2CPZ3fPmto4ZncX57RkcGwqzgEKaRRazRIAxStrUCBOgCEARQAFA2SVCwCfG5OwFEDv3myIzdljCehhaw+DHtMTDuwSemtWLoRHH1pyvNaMZzWhGM8G9LMmuGwJPgPaVVLadiwnUGkzK'
'~$b64_logo_siyah += 'yHiqhJhoNTK2YNtkHmMoQptQCP0sLWKgDEKJGAWSyEuJ7VXGDhboq1rsmNiLwgu8P6NZrTWjGc1oRjNe9mTnEJiSu6G4C5L+Uq+/EGpJFyT/HW0EmtGMZjSjGS7+P68XMx8vbaOLAAAAAElFTkSuQmCC'
'~$b64_logo_beyaz = ''
'~$b64_logo_beyaz += 'iVBORw0KGgoAAAANSUhEUgAAAbgAAABzCAYAAADqkhdwAAC9VElEQVR42uydd7xc1XXvv2vvc6bdpquKBKIIECB67wh3YoP7lSt2cAw4TnCJg7vf1XXiJHbi7jiG2MYGFyy5FzAONpIB0zFVqCFQQ6jr9pk5Z+/1/tjnzMwVQsXGifPeXXwG3TJ35syZM3vt9Vu/328J/+tDpYeFZg5TZAmbdSGvc6DPzSOjshDMoyySJWzWBfR4QZTxGI/xGI/x+LOP6H9lSssSz0IWshBxC8G1/v4K7uzsLE3qKjqZ6sTsL+onGbUTLFEZ9QWPRooX461X60dBBp1PB5y4LWrSp4aT/k3DbNkuyAgtjy1jkh7aB8p4whuP8RiP8RhPcM9NNYUK4vPEcxk/rUyL'
'~$b64_logo_beyaz += 'jjg28uZsa8wJqDlIJDrAONON0lWhaFCDqAHAoygeBUQEo4Jg8OJx1Ek1SYtR28Akpm39uDy+Dljh1S2p2eGHBszmZTIqT7UmvQWoDYm2x48nu/EYj/EYjz+fkD/3A+xFzdEg85BGUvkwy/YvGXtuQQovATlDkcNiLUchEXq8OBQPqBfFK6iKRzWkN21AmIIRQRAUA6h49daIFaOCkQKGGBGoyzBOk41e0oec+t8kDP9mRfqbhxfyvtHWZBcqO/Hjl9Z4jMd4jMd4gttl9LDAzqGnkSzey+8mTjT7vwjktaDnFSlPtRRIqeOoO4M6DalKFDWCAIKG78OL1fAdCCiohJ8hgmZ/KYoqCopXEQTUiMEgRtRElgIeocZQ4nFLndRv0ah6wxMTHrrtWxvf'
'~$b64_logo_beyaz += 'MpwnZYDxRDce4zEe4zGe4LJQWQBmHjTgvg+z5KSyVN5sjX1VRPFgwZLoKEA9S1xiEGNCusqqs0ZKyx62+WI9mvfSWu4bqrhwx/yUhDRnUEFEfajxAjyqRgUsRJGVInWGSaW2JKV644g8/b1Ppy+6J3sEmcdCs5B5bvxSG4/xGI/x+P80wfWwwLYmgn+wy1+M2neCvLhEZ1mljuLrHg+IURBVRUBMgBdDSZbxPjTkPkRAVbIXKpBXceLx2iywRARRyU6JIKJkjx9SYaj8tFkNCkYibyTyqhghig2GqumvJ4z8rM7wF/85PW1xfpp7+J4dT3TjMR7jMR7/HyW4XtTkbMQeFhSONSe9OiK+DHhegCBrKeAEjMGIH3PMQgvKGL5Xsjqt5R6NPxEEnyUr'
'~$b64_logo_beyaz += 'xvbjVDGYPAdm1V5eSDZrPVVFEbUYMRIh2CyVGq84RbGWoq2bQe+kfvOo2fof/1w/+2eAC9DlfProG4cux2M8xmM8/t9NcDkcGcgj883S10UU3xdL6VSDIdXR1KNewYbEJTRQxAxKFFSMGFQlAyhDgpNGSpJGFy7vuyGa13t4PI40PxwiiliJsMREFLKk5kMlJ2TEFcEQkT9LAEVTHCmeOk4THM55vClIm3U4anbgd9tl7Sc/X/+Ln0Igo7SSZsZjPMZjPMbj/5EE14PahdkC/3GWHa8S/UtBSheA4CWp23BcxqMheeWVmGZJJoMTJSCLgGRwooTfNe6f1V05zUQdqmDEEEmEpYBRiwok1ElkiLqvMsIwQ7KZVKqMsI2qDuHFIY0zZihRolMnUJBO'
'~$b64_logo_beyaz += 'ClKmQImiVihpB5HGiEYk+DQhFUspdqbGiGxbuNEs/+hX629Y3oua+aGnNy4tGI/xGI/x+N+e4BSV+SB9iO/l9xNE2j8kRO8sSLndaa2uomLANNNUTgoRFJM31gBtkPtp9NhkDBBJAC/x6vGkWDEUNCQiEcOw9rOZ1TwtS1nHQ2zWFWzjcUZkO1UZRW0da0yo07wiWAxx6POpR4CImIgylgirMWUm0M2BTJRZHOBPYD+O0C6dipWid+oRSvGw3bx10K79yL/Vnn9VSPYLxntz4zEe4zEe/5sTXOtC3muWzjMa98ZSmeO0niLqvPpIAJN104xkyUVbW26B1yh5cdYAEcE2Upwg4rMuXERMmcgXSGWIjfIYa+Q+Hpe7Wc/D9EfrSWQIh8d7EAcGgxEb'
'~$b64_logo_beyaz += 'oEoTU6AQROIqarWAYBswqYjBEot4QQkVnohFKBJJSUvaxQQ9gGkcxv56FFPk8LRdp8UKZodZ8/3H41+/+/rRDzyVQZae58pjbDzGYzzGYzz+exJc3nP6ILd2t8sBnxWJ3urUA1o1glUNvHuTwY6NKkxymr9klVqo2HIIMgf3lPx3Ia0VKFGkjToJq3mApfYGlrOIDTxM3dfAQGQNJVvBEgOCV4/TFOdcI8+IiBoxarGgBqMRllhQo0ZCerM+FitWwajFqqGglhhLJIqTlLqkUsNqkW4O4GA9xR+qZ/n9OLaYyMCqzXb53366/rIbNVBAGYcsx2M8xmM8/hckuGCvtdDMY57rY9m5kSn+e6TFY+tSrXn1xmCycizQ8o2KSM4FwYQqTZoHqjThQSum'
'~$b64_logo_beyaz += 'kficOjyOgrZTlCLbZC0PczMP8CM2RPdRiwexGGxaBC9opigwJjiZ5FlTVVH1Wa8v1IIGESMW0XCzYlWInMF6o1YscSRqM6lCqCKNWoxEoILBJBbjBSOKGIxIRTuZooelRzK3OIXDfM2PfOYf9fSPAPVees04y3I8xmM8xuPPOMEF+n9w8ugzK/42ovApq7acUK8BETQ1Z0aCsE1FMEpTpC0ZwUSlpaoKXxqRYMulSlE6QSPW6n3cb77Dg/ILdph1GANl24klzij+DsSTurRBXBExTZ1BLqND1KMm1nhTrOWfR1L8vdF4fWTsVuuKAyJ+FECUgqjpTNRPFDUdimsXYyejdpaB2YboUBGzv8EgCDFlYi0mllgdqUnMqO/00+VY/Yt4opn40xO7T3zT'
'~$b64_logo_beyaz += 'vM3ThsaT3HiMx3iMx59pgsuT25Xc1tFpp/9brOXLvCYpot6jtsGKDPUORgMyJy0WWmiDItmAIHNzZFC8eMp0YCiwyv+e38qXecT+iLodJSYm0kLjFYoxGCOICENDIyjJmFNQKpaQjFDSsPFCMZhR0WidUbNNDNstZr0QrcKxJtLi4xTNExuHV216lrNgji/fOr1e90d68WcgnGI1PtlqPDOSQngdKvWaGaKuVX8Qp5RmxIf+6uDJh7+hb90F28aT3HiMx3iMx59Zgsv7bR/g3gM7TPf1JTrOrOlIDVEbgMgQXsEg2Kx0Cr6QWVLL/SFziDIjmogBrykFX6EsFZ6Qe/k1X+QR+wsSO0pJyhgf4zTN9GuZQ4kJfx9HMaeceiptbSVSl2KsZdXKVaxc'
'~$b64_logo_beyaz += 'sYI4LhA0daCiGWNTRAQT4FIfkrFYJJMuGMxWo/EKo+YeJfpt0UR3b6g+sebZuCIncMGUxPrTRcxrRLnQEk1GDQpJKvV6hQltFm5zxYGee0ZueBp6DeNJbjzGYzzG438+weXJ7SOsOqhszM9jCsc46qOqWsirsVCRZb0qGnUbjVJNJDNFzoUAiqhkOjRDmS426AoWy5e4z36PxA5TljYMER4XoEgfcoJqs/JLXJ2O9g7uv/deZh12qFSro5RKZf3iF7/Eu951Be2VTrz3LfViXmXimrRNyZggIiBGkCgkPJN5scgGEXuX1cINFYq/XlNbsSp7ZQZOtnBfo3Q8jhcdopF9pfHyOiPR6TElnKZ1QQqIv0sqvOyewR9vDX/LeJIbj/EYj/HYxzDPdXL7'
'~$b64_logo_beyaz += 'ePz4sWVjf2mIj0mkWvXiC9rQozX9RQwiqq0Gx3kPTJsibVWMCl5SSrRTkAK38B/8u/kL7ix8HRtBRbpQhdQneO+y5JY/Xu5F6VHvcc4xPDqC9x7v8iTos+owN2rOsps2LJutqBoRLEikECnYTD6eOnV1p67m8XVv3HQv6SudqV09xPBdU4oHLphWOOyiOcyJ8uQ2hzmFucyNHuK/nng4/eVnI7/pXMFf4KkvNCJp6NfZ09NRf93J0y+s9NL7J6m0x2M8xmM8/l+P52TgaS+3RPOQ9GPRo6cbF/3YYvdLqdcUYjTLokKjamsKtrPCLUtqgdDYdCXRTObdwRTWcz8/5EMss7dStiXa6ApJU9LGY+faONUGzR+MQb3HiMm0dYL3ftcgYrBSFpGdqPoi'
'~$b64_logo_beyaz += 'ouoJnJksKauIhvrToj7ov5VUUK/qMeInqboeY1zPpmL9rv3k0IWRtF+/ZPTB9QBzmRsBLGZxguMm4KYT4pcdH/voEsW8uUT5L6qbRz7XR99lPfTYhSwcF4OPx3iMx3j8d1ZwPajt43nph3nktIJv+6kg+zmSWhgnk5kZK4FuH0bbZMqApulxUwrQ9CJJSTEUiSjwX/oFviAXsSK6lTbTgWiEI0XFtziYBCgyEPsz2n+WxowYrI2xkcVaixFRzbKg9y3on+z8Zf7IIfGF4QIqOubI81EFiqqKolZFreKditY9aeIlPd1J8m9133/HjNLs/3Ng5cjpi1mcLmZxCj22hx4LveaB5BcP3uN+8p7U1F+QUr25SPHSEwsXvnchC10vvWb8ch2P8RiP8fhv'
'~$b64_logo_beyaz += 'SnC9qFmIuI/y8FEFKf8QzFSPq6mqTdUF9r1my7+GCssj2UQ2EzpaGgTetqEhEzwpHUzAMcw35FJ+En0QH1cp04lvmQaA5to1MtCzKZoL7BDTYGNGWXKLIouxFnkW0C+DKkWFUMiJiGZJLO/phcfUrKLzePHiyaXaIR16vKg4C2oErXuSqkpygKPeV3fpnTNKR/z9AZxRhoVuIQuBPqDX9NBjH0h+8eA96U9ekjLyN0bd5SdVXviSPvr8eJIbj/EYj/H4b0hwuRTgEyyfUjTtC2Mp7O9Ja05d5HASyCEqjXlqqngEr4rXvDqSxn8m8/BwJLTrRNboPXxRXsoj0U+pmA5Qi8dlgmyfPaZv9NAyn6ysisuSW8MMJTynquJaCCittZqqxxjTuOU1YV5Z'
'~$b64_logo_beyaz += 'hqdpDNfJqCgtg3QkzCfQ3HFLAsAabs6o+sjjU6dJTSWZqZL+qyttuWP/wuEvBRzgoU8CFNlrAH9vesOXrUn/AtHJ0GP76Bt3ORmP8RiP8djL+AN7cKFW6eWWyJn4miKVoxOGq6jGWXmD0Wb6asgA8r/WMCXAZJbKJkxpQ/FUdBK3cg0/jj+Is6NUtB2HCyNupCWzNNJMRhQRixXBRhGqSr1ep1obAcDaCGMsqXNhAA80+nSNlCXC8PBwEGTHMcVCAWvD33jnkEZvsOkg1vKCGq4qXhXbmF7gM/pjwEwNYATr1aWgzog93lvzs+mlw78SifnE2tFlTwE2lwb00GMX1hY+QY0nxi/V8RiP8RiPP3kFF+a49SHeyswvFyi9rKpDNYeLGwIADXqxncl/'
'~$b64_logo_beyaz += '0mqA1ehymcwuWanQyY3yKRbG78JYR5EOvPiWMXAZvTEnlIggxmKjCNQzPDxM/8B2RoZHaO+oyAknnMCb3/xmmTp1iqRpQmQsNrIh6WVVWv6ves/LX34RL33ZSznwwJkkLmXHwHaGhgdIXYIxBmtzGDQT7dECW9IyATz/meRT58Lr83hxOPHijMdHTl3dq3OKe2fdJ3dNLx3xxqyaAzAZsUR4Dtmu4zEe4zEe4xXcs0Q+pLTPrPhwQdovretITcVFuU2ykPW9sspMWyqfnEZiaJZBIbkZIrVcb67ktsLVVKQD9YqXlPxxNbM4yZOJMSHZjIyOAEocFeT4E45j7tzzOX/uecw5eg4zZsyQ9vZ2TjjhBDZs2CDWhj4coCb8SxRFGGLqieOyy97Oy152'
'~$b64_logo_beyaz += 'IZs2bWLZ8uXceutt/OpXv+K+e+9laGgQENrbOzEioRrMpAy0TIoL6Ktm/UFUUEQNTjwmE627ALOKYE0YnuprRswB4L59QGn2aYdWp/99IKA0NHDj0OR4jMd4jMefMsH1ZFq3j/HYSyzFvlRrdVRNTtMPxBGTQY8tc24yv8fGnDYCJVFRhJhYinxHruCewrdok87GZIBcOqBKU/SdfT9aDfDj7NlHcOHLXsaFF13EqaeeQnt7e+Npa7Uag4ODjezgvMuhyYYUoMG4VM/27dtxzjGxeyLnnnMO555zDu+/8u9ZsuQxbrjxBr53/fU88MCDGGPp6OjAO59NH2hCng2ZQtMIBW0o/vJx4x4Vg8+IOEZspKqJ4lRN9O7HS5sOOaxy2sUrt909wLjQezzG'
'~$b64_logo_beyaz += 'YzzG40+b4II3oriPsGJmJPY/UTVenFdRIxrYHCazR85ySAZJjqXcB5sraSSwEiW+I+/inuhbtEsXTh2BjtL0EwGyig2GhgcBOOecc/jrv/5rXvrSlzJhwgQArddqDA4OiQgUi8XGrVKuhATnHGmS5l9LnphUHc452iptWGs19Sm1apUkSTAizJlzJMcddyxXXHEFN930S7785a+w6JZFeK+0VdoaRBdt0fc1+3SZi3S4Q9aqE230ACWDMCXKLMHSqpH45cnoyC8OaTvmtU8MP7IRsDShy/F4jkNB6N0HMf38AEyMn7nxGI//NxKcHM3R0sMCG4leFVOamcpoDdVIWpiL+VouefGWfa0tq35OvkANZenge/Je7oyupc10ZixJzRG+Bu0/LhSo12tU'
'~$b64_logo_beyaz += 'qyOcdtrpvP/Kv+fCiy6iWCwCMDIyQpqmRFFER0d742ernniC5cuWs2N7P3EUzJfT1DWquZDogni7VCxyyy2LmD5jBgcffDD77bcfxVKJerXGyPAIURxRLpZ49atezUUvu5Bf3HADn/rUv3HHHbdTiEoUiiWcTxt9Qs2rzyzZBQuxkK69+nC2JJtVLgZHGiQTmNirq4nIOerNjYeXj79oxeiD66HHMi72fu6TWy9G+vD07UPC6hs/b+MxHv8bYq92rbkN18fM0vdU6PpsnZFGcsumoEnOMgydt1x/1nR2zH8j2XDRDqbyU/kYN8f/RkXag2eJaW6psxSBtZah4WEOOuhAPvCBK7nkbW+jVCwyOjJC6hyFuECxFBJdf/8OfvObW7j55l9z11138fjj'
'~$b64_logo_beyaz += 'jzM0MCwdbW0oio0tv/3trcw58ggGhgbp7Oric5/7HFf+3d/r1ClT2L5jB4gwffp+HHfiCbz4RS/iBc9/HrMPOxysJanX8Rr6f3EcU6vV+OpXv8Y//sMneHrjU5TL7a36g0aCzs9Hs4rN/i+CxYIYbEbMscQYjTBq0oi4iMgjcUFfuXLg0cf53w1X7ula+2+viDKbUn3ojV3dh7SPHAAFRNQktcTm90mIUU18ZAtpHEmqUnfeldPur/aPM1v/P1wve+ndJ9u8PuYr40OM/3wTXK53+yiPHl2Uyu8QbQOnqiI2N3ts6ZWFB7WNFQQJ2rdccK042pnEIr7Ej+MPU5a2xqRuzdxIULDWkLqUWq3K6+e9gX/99Kc44IADcM6RJCmqnnK5DMCjjzzMD374'
'~$b64_logo_beyaz += 'I37wg+/z0EMPN469VChRLBSxxqBeKZYLLPrtbzniyCMYHhykraODz37mM7z/fVcyZfJk6klC6hwjoyMkLkCZU6dM4WUvfSmXveMdnHHGGQDU80QnQqFQYNUTq3jXFe/iF7/4BeVSG8Za1GevJV+3VRqDVMkkEgHWNSoatHeiRgSjRizGW2Ifp5EpFI2Rx8smuujRod8/xnhP7jmt3LZc0j6nMxr5vqjOQsWhWK9qW5aknOSTgtQwUqlR+nTH10c+qr0aqr/xIJgQzN/NPebv9O+efv5cxPw8wfyPbKDG439BglPUCOh8efwnJWm/qM5gYlRsw/8xcCVpcd/PahbTyHE5A9KJo027uZ8f893C2yjZMuozz8nMjDmv2qrVKqVSkU984hO8973vaSQW'
'~$b64_logo_beyaz += 'gEIhwI2LFi/iy//+79z0y18xMDhAMSpQKIbfhcHcY9mbbW0VFt92K7OPmM3oyAjlSoV//dSn+MAHPsDkCd0kSYLX8Fcmq77SNKVWq9HV0clLL3oZf/Ouv+X008/Ae8/w0DAiUKlUUJRP/OM/8Q//8I8US2XiKCZNU9T73OorJL2G1bQ0vDGNhDpYNRO8YzAYrBY00jiNpVC0Yh6Lo/q5SweXbsvet/8tC6u5pbfXnD9/fgQtLKOxVVtjjAMs9CLz9E/5+vKe26InDyqcYdctKsXudJeQADZjv7bMItScF+SjSGxd7YrRwf3O7Fq4bnv2ARpfOP8XRA8L7Bwe1T9mxuKbubbNMTwDihi88Vhp7oJSiTDicGJQk+INGJtSG/khVywbr+L+ZyLa/UWh'
'~$b64_logo_beyaz += 'VhD3UZa/1lK+qMZQIorNWfFhgIw2ZWEtVZzSJIgErZujTIWnWcZPovdLISpgfKTeZFIvL+A8JjKMjg5z8EEHc+2113HueecwOjIa7LbiiCiKWLp0Kf/8T//C97//fUZHR2irtDGhc0JwSXFpi81Iw2cE7zyJK+QyAXKZgMn6gt45UJ/NpKMx5btYKFApV/De853vfJcf/+RnvO7187jy/Vcye/ZshoeHqdZqWGP4P73/R4457lguu+wdOjI8ShxF1NNkp8VVaOrVM4wsX9tF8BmgIYDTRMRoZFRqEeWjxLf9Zy+8to8egYXyZ74rNapqgfKdt9568Iff9+FZT657qq1SKgqKtZbYGxEcXn2apmlaq44m/S+78PlrVfXJ++67unbKKZcnf6LVzkgf'
'~$b64_logo_beyaz += 'rnrZhsuK4k5Pa9TCaEJ8jipLaIiqiOC9ihgcVqIapc9NWLhum/ZgZeE48QfgMu6NTeWJY3ydQj1KbUxEihqTmub1meaJwAikKLFXjA+TFp1AhMVJbqLnUE0Ag1WhbuIwDks8XsKyleIx6lAVrNqWx/B4UcSDDibY7Uu5aeNC5iV5pTmf+Sr7kHB6WGAXMs954QMxE/5e8aMgsaF1Ex2JqhAHY3YTC95qVE5k9NuovCV/jPGr5c+mglPpBRngjmKHTLkzksKxkKSiakXy6kyzIaBhH+uzRwzz0TSzV5ZsBE64HK6S17AmulsqpgsVpzRo+uF6GxkZ4thjjuMH3/8+hx9xOINDQxgR2traqNVqfPYzn+Xf/u1zbN22lYndEzAC9STJ6PoBNsx8uZoC'
'~$b64_logo_beyaz += 'bAGXprS1t3PTr2/m0EMPo1at0tbezhc//zk+9pGPMrGjA+dcgxySQ685499lbJHUO0ZHh5k6dSr/8PF/5LLLLyVN03xCgRQLBe6440599atey+bNm4gLMc65YAEmuQrQBE1cJno3jTdDQMPAnHpqqFiLlZgCRY0opiXTViwY96kHBu/5wJ8z6eSyk0+Or7r33o6/f8+HDr/ttjsu7h8YvqA6MjqjntSjbOatCGIb2g/winpB6oU42nzYYQf95IPvveSr6/uffPItb7ly+LmGJulDRy4vzyiltXuN+CnOZ2LMnRDlcBkIquqNENekuGy4dPxpk75w92BDnvn/OSzZR59/Z3zj0eL1Vq++AhgVFdVsrGP4R3O+Ve7Y6sOEY59/CprGfUjTEE/UN9oX'
'~$b64_logo_beyaz += 'Xhq76sZgRlVF1GiYHmmyzWLTo0hqHj+k+HWK3I66732Dnt+1HvteXjUyl0X2AFl/R0GLpzjqTkQMaJMNTb4xDpxpp/iIYlxj6G+/wyX/Pp7g/od22c++a1lo+hDfYSa9vSiV4zxpAmoNJi+OWia55ciTZpOv88U6VEJeHJEW+BG9PCl3E2s7iQ9woIhgjaVcLjMyMsSZZ5zJjTf+goNmHUR/fz/qPW1tbTzwwIO84IUv5EMf/hDDw0NM6OokTZMAW6oPFVdWuRkRrEBsDYXsVooLuFqN17361Zx7+um89PnP54VnnsF1X/kPprVViNQTGbASqrpIRHOmgWaP65xDgI62TrZv28Hl77iMy97+Dqq1KoVCASNCvV7nzDPP4Ic/XMikSd1UqyPZBAPT'
'~$b64_logo_beyaz += 'SHJGyEpexasLY3+yW9072ot1TtxvlP4EYmOxxmJEI+eTuveF95/adcarQnLrsX92UFBPT+Gq227e/83zLvnL7373h99bt+7pvxnoHzw0SdOiMdYYMdaIMSKigjgR8QGuFSMi5XqSHvLwIyvf87F//MpHXvH8Cw+44oorinsLp+9VLAlbrpKrf8KI38+lOMjeEmTMs/hsY6MI3hifFNo+NPmLdw8wv8Gf+v86lnC0AETOnxv5QreoICoi3oAXNRn9zGCMIlYVo4r4IBAVQaxgrKgYVQyozfAgk7m5Gglm5aZ1Poi2rECh6JbsLZSscdKYd1UyyLRIiycXqbzLSuG3f8WPvtnDgv1DctuzeXnoLYpOZdVsi8zx1Fz28A7US8jVXiDM0xJRBW8Qk0pt'
'~$b64_logo_beyaz += 'xJPeCjCHR8chyj+XCi7fZV3Jo9M6Tds9Rsz+TtPUqFrBBJWaasNh0SA4HFZjCkSkUkWz+QBeUtro5h5+xLf4K2IpoBKSkDEGYy2lYokd/f2cd95ZfH/hQrq7JzQqt47OLn7wgx9y6aVvZ/v27bRV2kNibDin0ETCs3lwNrvcrYBtGRvgVUmTBFVPLELRGKLIItaSep87HqNq1KN4FZwqTkWCSbQ2BG7GGKIoZnv/ds45+2y+9e3rOOigg6hWR0nqCR3tndx222288tWvZGhwmFK5kg1ZVZzXIPb22oAs8z2sFRiuG950VI02ifnWY1OZUSlDKgjGR1oysY2f7og549btt677c+rH9fb0Fj74pXfOfOfff/TSm2++9cpsr5GExetZrzfd6Wuv6sVG'
'~$b64_logo_beyaz += 'sb71jRe9+8q/eu33O488ZUsDzf1jqrcMVhy5tHRxSavX+pSaCpFIU7eouUWBzwYZqrgoplDz8bWlq+tvHYcmx64TIqJ/Kzd832jh1anW6iCRCDQnLkpeyuFyI9jWUlmk1fjuWXcxufVdoz7T3DRBWizRmywAr17zXYgP7G4PamPKNpXq405rL7+GeUv2VMnlldebzbcvK2npqlSrdURtRivIl5zmsYSfOENcSKV2a1VLz1tAj5fxHtyfTwW3EIwg2mEqby9q+wFeXWLFBCFyY0E2jUsqxVGii9F4mAfj/yI2JUQiRAxl7WREN3Gj7SOKTTZ4NFyGzjtQpX9gB6effio/+tGPmDR5MqnzxFFMR2cXX/rSl5g3r4eBgQHaKu1hGkA+JscH4obXfO5b'
'~$b64_logo_beyaz += 'SGhGIApVGBEQGyhaoRQZ2kpF2sslKuUipXKBOLZYUWKBkghFIxQMRPl+MN/U50NZsw+hV6WeJkyc0M3tt9/OC573Au6/7z5KpTLqPYOD/Zxz3jlcf/33KJcrWBNswoLLSajWgk2Zb0xbCHtToa1gWbC0nTceUeeKE7fydNUhRvHqjVfnvJMZw3X3mbDg9/7PL3TBqEVe13fRpK9cd/2Lb73tnnenqROEVMN+Q3ZTgclONytiSOr1wtbtA8dWI9PdS68x5o9bILQXw0L89su7Do41+edsPyMN7CEHAPJF1mRImFGbqtkyWu7uVRDmjFduOWwniL6780cTFE52pCIZsTrHcBqf0wxTtFixWDHZfyJGsmaZoCKKiFPEKfm0SFFFvCIqiFeRYH6Xl0om'
'~$b64_logo_beyaz += 'G2rVGF4lqo1xXOIRoyoGjAEiBakzUospHWqx17yXBeX5zNfdoQNz6FGASOV5ZJ9Wn9eOWFG14oPNe9Z2CI6CmYBq8ULmuXksHPeS/fNJcCrzwH+Qh7qBtyUy6gPPz2YGytocb5NNAajQzRP2Xv5DX8GIbCbStrCtUUuBdn5pP8dQcR0l006wO5GGwXK9XmXK5Ml861vXMWHCBJIkAYRKWxuf/9wXuOKKKygUipSKZbxvWnblrlf5BkppVnORMeGSM0JkhFjCaPECSgFPCaUoivEe8R6rSpwltoKE5GYFDIoRMOI1hxbzPZr3Cl6p1Wp0dnay6okneNmFF/HA/b+nc8IECsUi1WqVF77wBfzbp/+V/oH+xt81Rvzs/LnS0JMrRAbiMp+6t5t/et4A'
'~$b64_logo_beyaz += 'bzv8KdaP1vHUcD6xqa8lzpvXntV5+quhz/f8D0KV+QT0BV9a0LZt047DvvrVb71reGikFEWRQ/fZJFrIsw7CshVPztyyZcukJfSJ6h+ZV5YE24GKG/l0JG5/VRLI9lrN9bjpQGMELN4WxCZR5ZPdn9/4ZEZOGZcFAL3Ze1Uftserykyvzvnm7KlGdZbXZT7bLao0BgjjVcU1oEcdw17NJTVNwz/JYGMRJRufnDGPc8DSq+Lw4lDxmVtgvmlpVIcicV1H6xGV0waQCwXRHhY823UqfYjv4Uvtip7kNEFFjEfESZOOFChJIuSqYEQcqaL+rvEr5c8swS0IKUgLRK+NKR3iSVNFjWYjYSwRhpDoDJZOurnbXMdX3aupui0cnV7AsG4lYYRYSjxib+SB'
'~$b64_logo_beyaz += '4vdosxMJeynT0LoBpC7l85/7LLNmHUK9XkdVKRRivvOd7/D377uSro5uIlvAt459y5JcY3fYqCrzHprHiGJRjGhWwUHFQmcsdMZCR2wpR0JRPEVRSqIURIlQIrxEIHH2fUhukqER+YBVDcSSbDRPpdLGxqef5pWvfBUrVqygWCphjKFWq/NXf/U2Ln7Lm+jv34r3jjR1mU4ug3iNbZ4XwHmlq+hYvLnAL5d08dkXVXnpARtYW62Rygipr4n3Tutp4Z96Zp3ctZCF/jnrUe3rBSSic+fOjXr+pmfCP3z8C2/Yvm3gSGtNqqp/6K5VQHDeU0+SA+qJTpnb+85ynkz/GGhy9K+7LymIe3XqqKLYjN1CAzjLynWxEBlcFFFIKdxZnvzqL+UV4PiSEWIR'
'~$b64_logo_beyaz += '88P766MzjBasB4dKo7ohwzoUIxllUZyqOFXxID5U/Q2etUqLFnYMQkSz+5Y7JuX/NVCWsbMlhVYGtbRwBEwor1AxYlQkfvEe+m8CUKBrNsghDhcsmHItyS4niIiiEquwpY57cLz/9meW4HrAz+WWyBj7NjTDBmjS161ECEKBCgWJ+LH5ID8w76VuhjnaXEAX3VRlGIdnO+v5ufTiTL0xh81am/WvIpKkzqVvv5R5r38dI8ODpGlKoVBg8eLf8o7L/5aO9nbEmIxOT5PdKC3YUstFZmhOMbANuFKIBIoG2qKQ4LpjpTQyQGFoiHajtFuhZJRYtFG5WfFEEsxVMrSqkdryD0+DRicG7z0d7Z2sXb+ei9/0Fvp39GOzyeG1Wo1PfvJfOOTgQ6jVRhGT'
'~$b64_logo_beyaz += 'b/4MxrZYneUJTh1pWqNOlU/eq1S317n6rAHmTtvBptRhxRlUk8iXj+jvn3RpWMN7/kdgEFVl0aJF7e+8/D2nPLpk+RuNkWdLtrKb2zMgT2sM27fumPzYytWTzjv1pfGYymAfK0yzELfjg6fMMunwvzjn07wn2DJ3t/nQkrNm1XgkSdonXil936y2vt3jAednfV+vepanqaVuJKTQsxaVZs8sGDk0N6Z5dRWGI+eJScaW8/mWNs+SrbJtbSbSvJgaMy6SHLyUvNeX6U8Rr048HBV6bD1+10X/0RlaLSdHWoiNkDacmrLqUfKNtoSbV1VDLAbz2JGsXg8q44OK/0wSXA8LrCB6jp1yntXyqanUUkVtg1shgldHhQ5EUr5j/pbF8X9QNJ2IWObI8wKs'
'~$b64_logo_beyaz += 'p4422riTb7KWBzFpgdQnaDbmplgsUU8SjjjiSP7pE59geGiIJPEUIsPKFSt585vfQpLUMVaCri27enMFmShZLy9LZmQXvgbZuWQwY2SUooFYFFGPRSkbT1fB8P5//Qwf/NQnmRRBu3EUMtsxK2FGnG3uFiXI2TPbFlXNRsg1kmz+wfGqTOzu5q577uFd734v1lqSeo3a6ChTp0zlX//13zDWEFkbxvSYPKnlk8mD8bJXR93VKfhhbt00wk2PC13AV8/o56iJdapa0oqJRdR6Vy+86+IjXzDpf6qKu+mmm9p++bOfzbrpxluuVK9d2dJjdgU97gGabL2PiOCrtfokl+r0etF3/BFYmqhYigNrPlEw9aleqUu+QzKSC8ozbon6sJPRxBYkSm3lPyqf'
'~$b64_logo_beyaz += 'fPo27cGOQ5OtmwaVPvr8+9p+MFXhZCc1RdU0LA0yQojJEMkA/mhDAKASars8Y4lq9hnQZrpqmWncJGGxkwwgq9GyDXCzYdFyOeUS0xb8WVVweAQzoUi1lDuiP7P/9mg+ceTcPJFaJLNjaKpKmukaDKoGiyq399Hne0L/bTzB/TkkuLyhan18SUFK1mB8gHF8hnF7SlphRDbzTS5lWfRfdLAfKQndcgiz9AwcCW1MZJinuEOvwXhLNR0NRsQZkBBZQ2QNn/rkJ5k8dQr1ep3IKIlT3v72S1m3bjWlYoGknjTYUmNmE0hzMkHGH8aI5ruzRg8tBmKBKOu/FQ1QHeXgw+Zw4TveyyuveD9HzD6SqF4lznp1VgO0aYVsKnmLTidICKSVr9Vk4IWd3Oho'
'~$b64_logo_beyaz += 'lY72dq699hr+8+r/pK29A0UZ6O/nNa99NT09r6M6WqdYKJLrCfMPihfNXF0cTh3OJzjv+PqTMJrC/p3w7RduYr82i/cTjMWkuNLMHZtKl/9PVHE9PT2FuScdfcAn/ukLV4xWq2cZK0nLNfWsFdoeMcpwcr2IVDZv3j6r1BG19/T0WJF9I5osyBLTwJUHvLpkBl7vnHpjqBirBRtpHMcaRxFxFIU9h5GASttISokWn6xNO+EfFTUsGE9urZGTJtJq6awIu7+qpoiR1nc6kD3yiRnaJFIFgVygiClOwugQr4InyEacGHFGxAnhX4INhM/4K14yer7JCd8Zg1G1dTfV2JVnv25JeIDBYjF1Szbv6hmXaUjib+Tb3SJytpMEUUxe9mcSiIyPQKYDFlGM'
'~$b64_logo_beyaz += 'SSX1Cfqb8SvlzyjBhV2Z+L9j8UxD/OI61cZOPOxVnMSUGLBP8zX5K1bHt1MgLN4Y5SB/EpP8QaCWTqbwW7mWIbOZSIqhMvEe9Q5rhP7+AS688CJe/oqXU6vViKylrXMCn/vc51n820W0Vdozv0effyBaJhKES9aKYEwmm5ZgQ2Ey1D8iq+AErHgKRmiLhQkFoZR45r7iNVmvy3P8GWfT7qA9hqIJ5JMoY0fk6po8iebyg0zEQwtKCgjeh9eZpgnWWj7y0Y+wfNlyypU2rA2mMR/5yIeYOHEimpk206Db+GDrpT6TESheDdbCbZscGxIhjWIOnwEfP281iUKksXHea7Vm3nbZySd3tUwA/xPv4MNLX3DNNRPf86FP/sWqVWtfZ6y0ygH+0MgJq1hr'
'~$b64_logo_beyaz += 'GBgYYsUTa/bb/4ADCwsXLvT7eow9C/Gbv/q2DqmOvsJ7We4KlZWu3LbSldtWpKXyiqRYXpmUKivTQnmli0srExuvdDZa6kxxRRq1f6DzI7dtprc5BGMvKlDZy/s8pzdVbdz2BQr+Y8PB841GNFQBWbLJa6Hcpk8UzZxWVUM3XSKJo1gKcSSlKNJiVNBiVJBCHGshtr4QW43jiDiOKMQxxSjcSlGBUhRTjCIpRFlB5Zv7Xml5s1pN+ppGWSHnGbViUHTbN7mklsmidGzhT9Z/kxNFzcGqPgUV3flstkoUFBWiSNWtSzD3Azwb/Dke/z3RsOpaGHKFq5iJLylqaWpKre5RGyoXL0XK1OwOrpf3sFkeJtYyVR0hsgUEYQZHAIZY29lgl3GPvZ6iKYEP'
'~$b64_logo_beyaz += '7CbNeNm1eo24GPP+D76/cRBtHR08+uij/PO//AtRFDWcP/KpAirN+o0MdVcVTNbLCiRdJSJUYUbCSmuBAlAynk4L3VKnY/oETr/wVST1hLgQM/v4k+kG6pFCquDz7WTo3TnC184EejCNfl+TvaXa3BqG3oMjsjGbN2/mX/75k3z9G1+DjIxyzDHH8IY3zeMr//GfdHZ0kLqmX2UuP8iAWEQMpThmexLx6HDKrBnCyEjMC2dv4Q2rl/HdB+fIxFI1VVc8dNvq/f4CuH4uc202DfxPFSKgj912W8f3fvKTY27+9a1XgJYFk7QUo8/BYhp2yLVaMml7f7XY29tb7OvrqzJGRLXbbKIAT9iZyebD3/Z3UaXDiKwrReVOO1pPCmWPIXVC5HQ0Ud+mifO+'
'~$b64_logo_beyaz += '5qJ6mm6NO+rL//o/tupnRUT2qnrT5+g+f+AbIn/cid63Y5OFzHO9cxYUti01Z3ocImIanwGVlvn2tHiSKCpeDVGk4oaV9CHFVEFVmsUXKkbBm9zfJ9PIRWTkN49Xg+BxbUbNbMG0J9R9zqrMX47kDyr55ylDIUWyVobFiqwCdB4LnzFvcUmwwkPEnmeJTUI1UYgCOcY3USSa0CkYH0vB1hm9daHO25Yb1eeuUHtvKD2fviaw+odsQaWX+fs49aDvT5CI9/04nsvoo08bCe7R7FosauVFJtd7adatUIMzI/xQPsxGHqakExhiKykpxocLa6oeRpVhYinyW/kaw2YLZekipZ6RVBSjnuHREV7x8ldw2qmnkiQJYoLDx8f7Ps7gQD+VUltjVltDP6nZ'
'~$b64_logo_beyaz += 'dG9DYypB64dbIMgBDA1NWySh9xahlMQzsWCZUK1z5kWvZcohhzGyYweqFQ46/hQOntTJRjdKPbIk6knE4DykWYJzAuLy0sWEXiKEn+eCz5xF1TxqysUKC76/kL9+5zs49bRTqdVqAFx66du57rpvU6vXGmwsFJz68MGUxsaQyMaot9y6bZiLIo+pp7ghlctPWa13rZkiTw1MYkIhJqlFr0e4frGe72Hxn7SAu+KKK4qHHHvwjMuu7LtseGhkVhSZuuq+TYffqydS5bFlj08CV2xvb/+DpBCHXNJX7e3trZ/P8sL+EztrsmN7W6mzQxMnkUZeRwerqs6qK1hX9+2ug5FkivXD288XkcXPXPivuuyy+LI3TA8/P39+vpQXYauBSQ6o7WYzWdxpA7Cz'
'~$b64_logo_beyaz += '8bTu1EjSne73bOQd03L//ObZhYgeqN939X3ys6d+Jn19fSn7aBLQS6/00adDa9oP8/gjnXif7yckgyMbh5/3xiR3HxFjhH6v5lVXceEtf0h1nz/4ZdwbCZsOV0n/s0DhTEeaeg0b8pzWmA/zaMyWzD6nJoMWVfXRZ3uyvPJS3NleBRVvgj+tzWwAdyrNJcdLPaLc3JokQbRvnzYRf+zAwX19vucueuk1SzhagrG1+L7/4f5jlMOTgvj38ruJCqc6EkSNyduoRVPk5+bTrNY7KNHJiAyQEoZ7Jr6O1ZgOpuBI2CJrud/8gKK0od5nfaZQoXgfFvC/vOSSAHE4R6lU4u577uEXP7+RjrYuvHfBXV+DYU9W+hNkCSbbnTU/swGezGBKUSIDBQNFAu2/'
'~$b64_logo_beyaz += 'IJ6yKBVN6DLCqa96Y6j6Igsupfvw2cyeczRD99/BUNnSpkriPA6DE8F5JfFBNO6MBv1bhnkYDQ55Mkb+E5ibIlAoFBkeGuaLX/wi1153LQLUqlWOPfY4XvCC5/GDH/wwmwiuY3aDY3bmIsSR5d6tMc6liBXcSEpXlMrfnriUDy86z4BRXHTeew972f6fXdG3ft989vZ9kfnCF75Qvvxtf3PhqlVrXhUkAdhdVCuyi0pDMxhtr5/LiOnauG2w7SBj/uDX86bTJ8bl0fLkJ4cKR9aS+mRM1G6M2ESTVIq+7r3zmFgja/1AoVj13m074UNff+KJ+as3H/K8vipAb+/caP78RZX++3405ZaVW/erp75ww8UXR9UUa61aVSMiRtNM5ChxrEZEvaqoeglK'
'~$b64_logo_beyaz += 'dWslEoNzJlUjkYh6740xRryIGlWvXjV1KcbE4sUHNbQXUWNURFRE1BjrcaDqxYtEkZGyCFHwFPeJiqZGTZokXsV7TbxXVedr1Vpy1JHHVY+ZM2fgZee8Ztt8nd/PfYye/77z64sX713VnzMLfcKZhkK7o15Hg2FQbiA+VqSafy0+1lKUyPDNV/OKW7LqRtkr9HdM8gfQ6Zzs+pAl7zA/+We8/iyz6FOfi9+e2VPL+xt4xSZSdR59oJV70LpI9yH+9XxnhsJxjkRpmOvpLstfCfilTamNGNK7w+MGkspl/HQycGD4i1rsMZKCizCJJ5ATgmLXmwSIiW1Msuk/eNXafaywBdDX8fWZlag0w6eaKpIoksSk3lP2EYnUwBaJTB2wqBoirTG05lu85Q/2'
'~$b64_logo_beyaz += 'fe1hgc0cW3zzZ19qN7RNjvFdntCj8YiPSL3Bah2IcAKQosZjxGT2bOHFxA7UQYIQGc3uG6Ain2UFJ5aCeHyU/53iRTBaZWRJ1NI0du124umRxgcBqSUSUSdt0s0D/Ixl/td06TR22I3UzUjGXDKkmlDWbgpSwmC5nx8yIOup+AkhCUpgPMYmYnhkkOOOPZ4XPP/5JPV6w9HkC5/7PL5apdLVQZJ4XIueRfJ+mGROqzndN7usosx30mQU/1igKFAQpSJKCaVNoD6UMuXIo9jv5LOoV4exhQIoRMUiB595Fk/cfQdVC6kodQv1DLGMNFSCXsLXCLgWmnPDQhZa6P+ZwNR7Ojva+cXPf8EDv3+AE048gZGREQDe8ta38sMf/pAkTbNEbZo6rJZROopQ'
'~$b64_logo_beyaz += 'srC8P2LdoOOgLiEBRoYMc2ds5YJD1sjNq45PKxXt3jJQOQf43hKWyJ8ouemaNb8rf//678/5zaLfvVOVSISU3Vtwhf20qkmSVOI40j3AmLmNrkaRZd36DR0P/n5J5+V/90bD+963zwc9d+7c6PCTTpvwotd87B/WPr319YVC7AWJMy6fQoYPN4G1NE1T09FW/OpdD3yur7d3UQrwwdd/8IB3vP7i195y9yOvEzEHiSEaHByWpt5PpbEGPjPJy67gm5au0M6nTVpI8s3tXGho+SZ0pYKK0YDQN+ShoYzAtz6WBO0Z997/+8QYO1AsFTccfugRy4457Nj/+uqHblx8xym3bnvLp1+yxwVuDo9qSBJ6Ln7s26wtHEfUN9fmDLkMWVl+EXb5CzOLOfmj'
'~$b64_logo_beyaz += 'qoWnnN+GpF5EDKE606yjLU2wP/u/KiLqDVGkuMdzndrOVUaexGPkDIOd6qSegBpEMOob6lvf0CyFzBcRiyd99CAOWD5mMyD+A4bovSm1qiJxeDavaVAN+uajiRjEWSgnknwIz7/2sMDsrUlzXl0XpPDP6swbVdxI1l7UBKtQx4fGpaR4sdmQai9pPdbC84AH/4DNseTHKMCbufZ4MM9H3LlgjlRN91Ns0QhWA8NeVdBUPabBP1ARRPL5Lo2CWDKVqhp1OBFEVMBkF54HRCMULyZztwnko0gQNhY0fn4UMm0PCwFLfF5E2TiqqUBUlg62mCdY7L9OkTbqMkrNDGeHFfhDXlI6/QwqOpUR6ecRuYGIGK8OxIe5ZtYSxzFDI4PMe908Ojo7GBgYoLOz'
'~$b64_logo_beyaz += 'k4cffoTf/PImJnQEaDKSYKzTmACeLRutVVvOjTK5Zi3zn7QiFC2BMSlKm4F2YJJVyjXlhFe/iaizm9rQABTjxkdr+jkvYPpXPkNNlFEDw14pGKi7zBlFAhzp8jUmS3I+PGfYuxrJ7Hto8clUjBG2bN/KNdd8g8+f+DmsMaRpwty553H44bNZvnwZxUIpvLXGNOQQuQeD957IpmyqwiObHAe110mzWXdJKrzhmCXcsf4grSeTKSXmhcD3/lTQZE9PT2HmzBOmvu7TH3338PDILGtMCnsklnjv1VYq5fUnnnT07+++64EXpWlayBiRu1vdjCreGlseGhyZOPhUfxkY3teEvGjRIvvhyy8/c+mqdW9JU5d/plrzT7RTg9E6T9TeVmqDqXFf32KvD/1k'
'~$b64_logo_beyaz += 'yqe/efOLb7z1/k8miTOSbWisMY0+8Ngmm7DrGqLZkZJmgnvmvkBbXRmbp8nkbN2Wzk/QYzUBs+xyFKXRzG0k0UigVk+AZMLIaPXAu++7+/T7H7j39Xf9/o4fv+O17/rsLdc8sfR5lxzSv5uKQfro8737/bSyZaOeqqTBxgYNhLCA1UiTZ5Ifq6qFyFPf4dFFffR5bfIa/6BYwkJZSJ+7nJ9PATEqLgnE50yioKGa0/wYch2e4q1YUk3v+iav2tHsk+3iAhR9nlGDy/DOsVKDpuYvS+Bqsaimt/fxvDTo617nLuPeOGXNXCW1Dh+jmlW70gSjGl4uTkE0UQT19+6qutzd9d5Hn385X+0APc1pKh5fMOJNeAdySqniw/WnXo23RLGqXzOMWZ73rfal'
'~$b64_logo_beyaz += 'xxbgXHFv4Gtzjdj3Kv4lscYlMDjS7FIOo10ySXWGdOWiEml4H+dLghLGUTSBAEUlmKRlSspsi5ezFjTr3Qpe8bEUy05rn1vI3640oYIjOGurnuU1zeokixPHzXo1dQaItIyzNTSvrzKdmMfTxiS6mcYKcxsb7ZIAT7asX8YIqp4JXd1c8NILxiwH13/nOwzs2EYhjrBBOxOSCgFujEUaNlqxEH6W3SIBa3Jaf85+VCJRSkapWE93UZluHLNnTGD2y19LWq8jNszeFBv2Ap3HnEzXgQdSTutYa8J2WBs+DBmBJQjB40w4HiHExkhkILahisytwkxm2oOCTx3tpQq/+uUv2bZtG1EUMTI8TFdnFy+5IJwLY4P1UO7eED5A0jCKVZ+S1BxLtijUw1wH'
'~$b64_logo_beyaz += 'VKk6OKxjlFcc9pgZrRep+OJZN1xB8U/ApgysyQULOi59y3tevmbt+ldbY9xeJLdsQdD6Sy96wQ1vfdvrbm9vb9uuXvcKdjFGdHS0Jvfc++C0jhlH7HNCzo67cu/S1ad7pyaObD2OLYGfFxO+tr71FlmrcWz1yENnrmD7cKGnpyeqt02Z+svfPXJukqQmiqRujHHZ6w9e3NmNxk0dqk53urX83jf/bsx9gqc3+GxkbxBH5q6rqtnz5PcPf9/Sb1NV9Ur2s9zsFHUQ/kaCy5QzRlIjUnfOm0eXPTrvI194/789sebhw2963wOVZ6s6e7OFaPsWc5RDDnOSOkWNtiTwYLOfW3CRC629IRYV/8j+vHx1tmN/TnozHj3FqMV757VFleYl93fduTWpue/o'
'~$b64_logo_beyaz += 'HWP7ZGNINL6HBQXQsx1JU8beEPXlvcUWw2hV8TgUuQ2gm+0mtFU2HCHKUV4TZxAxYsjmLGBEvIjxVo03iBesNxir4taPUnl4V9XlbiBCA9BJ4ViQgxWfmPDSvYZs7AOTQELloUaN4KzEKmLuXci80czyT/fuw5UjFsKb+Oa/GOLfGC28AtU4ldF6orW6xyVZbeAzD3MP+fVNQCJEVMR4kZDBGvKPFnaCtpz6fIIDBLlIfr+QvY2zRCVH/Z5h9CvQa0x+oH9Xev7+RsxRnkRVnSlQ5EF+yRq9h4p2IhImchtjm6JLDQSQsnZREMMj5odIBEhz3fMaqPNDQ4Mcc8zRzDlqDrVqlUIcs33HNn7x859irSV1CUazxCZ5QtOWZKbEGY2/IErReArGN++T'
'~$b64_logo_beyaz += 'SQKsemx2n7JRppQMM1LPnJe8nAmzZuPTFBNFWZ/AoGlCcfJUpp56DjqqOBHi7PmtQKxZL8+E58kTbWyQ8HNpSBIiyatJzdxQQpKslMusWvU4t992OzaKSOoJ4HnJi1+IMZbIxlgbjdk4iGlabDjnwNdZ2q9QFZwLyS+S0B983TErzZGdm1Tq3Yc98uu5R+VwxXMJTW5+7Lb2H3z7e8ctuvXuv8sIJXtmMor4pFa3Rx11+O0vfNE5940MjVSnT5+6LXVpfg3pXiQpUtX9gFJPz95/AEPfrDemf+WkrduHjsuuV8nJQKqNoSvScsMrkTVm6JTjjlr/5IrN9Zecckpx5cb+aRs3bT8iq45a6XrP5e2Pfdwxm5G9fL5IRMQYW+sf7D/7G7/4ytvOvvD4'
'~$b64_logo_beyaz += 'jmfbHOXJIFF/aqRxAXCtwm5PMM3P1tWmAFq9GrWImjv6EP9cmA8HEoiKJz3LSYKKx+OyNVByx+Om72UAvlTBJozWFH9Ha5+sFeYDtEx6OHCkI/VZ567hwNJoCja0d14FEzmtb4jwtwFMZ7aGflFyvpW4HSE1NOf4mEb+l5amBBprUQRzx3d5+ZZ8VM8+kSpMfFZMMTYhCTQMMiWAxNlZyEwrsIZgYH0HwCbeuZdrRq8RRN/JgvY3861vxxQ/gHjvqNazYtiGmzdevHj14sMGIDR7BHGI8fmII5WG84LPjbYFQbIrSoIBdyh/xIRLTMOUbAkc+8xBzYiIS1Xf93MuH+kFTH6xWY1mG2QyaBpRYICneYDvU6IY+kFGSaUWhuPk1UZ2OjqZzHZ5khV6'
'~$b64_logo_beyaz += 'B5EW8JqRszQYC6cuJXEJZ55xBqVSiVq9Tqlc4f5772PZsuUUCwW895hMs1bM3f9Npk0zwWqrlJkhFyWYJhdQymQ9txaj5JjwdcFAh3VMjYVDX3NxRi6JMCbCSDbXzgV0ovPY00hGAyJu1FMkkFPKFkpWw/MaKBilaCTo5fIqMoOPbMbiNJKbNEvDs7LuUm74xQ3hIowjfJJw2qmnccghs0IvMIpa3BoyuYEPUwec94DjyQFPLW1ak0VReOKJkxyvP/7BdMQVC1sHp54QFqPnpA8ngPb29laKk/ff/zNf+M+/HR4eOdiOFXQ/a3Ly3tu2jratr3z1BT/wdVk+cXL3amvt+qD/26tEJQKsWP7EtIHN6yvd3d1mH46b+ZddFH3jW784aPPW7UdlUKLZ'
'~$b64_logo_beyaz += 'w5Opqpf2jsq6k086euNtdy4aedELz+64677lBw8ODx+cMc//VP3N/6kQUGtE/FMbn3r1tTcvnHPtm2+qPGufNOy5zmyS7xWfLf45dJejwD6zLlBR40jwcNtzRT8H0b/kxweAHptSV48an29apGVKB5mNVrbZF7HWw0qDfWxX9Pi8bybGn2oplEV8Cl6CXWAY+eYlr+K8Cl5V8TYg3fd8jTduDHPmFvnsHLwoAHFGRE2DkqaNgZqZGqDFK07VL2o9lr2JBbneTvVs1KFZ5qT5jI13S7PqU1WjlFrNobcDnJ8d856p/3AZV1UGpPYti31DQq2aw/tNMw5tzNHUzKEpSKhEvDbtQXPpZg74BcAn6IF9PpFijDNNqzxDGtIPRH1RyrHi//MHXHZrDwts'
'~$b64_logo_beyaz += 'H33e9NATFl0tn17QinicjyiwlFsYZStl2jBqSaVOKrUs2eYMPwMCHUxghb+DQd2GeIPPOlH5MaUuQRDOPvts8B6fyQDuvP0OXJJQLsSNSqxgQv+rKFDKPCKLxlMyQskKxYxEUjZCm4GKUdottNnw+0qWFEsCHZFQrjm6TzqNztPOwaUpEkXk2UGdQ53D1at0HXMSlVKBgkuwWQ+vYpSS8RSNUI6EkkWKFikYlaLNqjx8OG7Jb9KAM606RD0uTcLrvfNOhgeHKZXKJB6mTJ3KUUceQa1Wx9ggP1AfEptzLnOQyZmbyuYq1LxQiiAugI3Axp66Fjl99io9oGszT1enHZuDFs/FSjJ3bm80f/4Hplx66Udfs2rV6pdHkdl7Qbcir3jFSxa89MIX3f3V'
'~$b64_logo_beyaz += 'b9xw17RpUzcdc+xRG0zmL7o32c2rUiyWZlS1Xt6+ffpefeAbjz1jduXu+5fNSdN0+t7S4VWFyd0TlhwxZ9bWb994V617+tQJv/3d7w8fHa1NMoHJuSefzf9Nya3ZbhLx1Xp16uLf33zaxZe/uLCr41zIPNc7eUG7qJzmqDe6Rw3oT/wYBmXGb1CDxF7qWxzu3l1VTfvO2FuYsez86UbsFEWTpsNXZncnGgxSRNWoqgkcGG+IMWJvv5qXj/SwwD6TRBN6XqrmnAaVZ8yblMshWpUXLsPc9dZQBZ5v+ujzb2XBfiL2JKcpEiadN8+PNEHdsJh79RClUq2C/92+nadQUb2Fb+yvomemkioqjV1kY25dw6De48EbjAH/2Ci6dFfJ/tnOfR/zdUTKV1mN'
'~$b64_logo_beyaz += 'X5FSGxXxkWQlcya/2KkvLWMGY4/ljGvL7jLzzGvcR5vEJXnmR0YaHlPqrcaFhOpyp/pR6DW5zMPk+rfYlU4I/VlLvzzFSu7QsrYhREQSkTCqqdYyt46w44gkCt6SWmEJixvFsDEBYgs50OCcY/LkyRx51NEMj4xkouca9919F502sATL1lA2oWqrmCDOLomG7yUksgpKu1EqBioZiaQjgnartBtPh1W6LHQY6DRKG0phSJn+2r/CFkvgUgwGdSnplg145xDv0NERuo6Yw/TZRzEh9bTHJlRuJkwZqJhQzZWMUhalzYbpBEXJIVOffZ3BlxnjMspIMHhH2UasW7OadevXBpgySXDOcfQxx5CkVVyaNqZ7q3eM3beEr6oKaVQgrhSICmAKIBFKPdG4'
'~$b64_logo_beyaz += 'WOe0gx5i82h0ZGSeEwcFAbjq0+dP+N43vnfOg488doUxxqrueSEXwTvn7Yz997vnzW965fU337x4+c9/fvXI1JkzNlZrtadUda98M1WDcGrH9v4Zv7rhN5N7e3sKe5MUMgKLgbhj+conj0e1JMKe+5JBH8yBB854YPKM6VuO6jjKbB9MJq1eu/GopgrzOU1Q8t+YDPfkaqLeKyY2s7buoDJ3bu8YGDqHvIerpWOBQz1JSk7nzhd7bSWFNbbk3moMyANf55VP5RZYz03tKeeFCQHqG4IzCbt/1Sak6Btp2EvgLvrfPjtRQ/ybuK4TONvlE5VaiCVZhZW1RTUXktuEJDFZYtrAcgEoUjzBIPsrLqUxrlWzjWuKJ795VFSNGqPo45vpXxESzvy97L/l'
'~$b64_logo_beyaz += 'VWfhpZEWpwGpyajcMsZ9Wpq2gjifue8uWsi8+q6S/a6kAAuZ597Cde+IKb7ZUauKEOcM3xzAlZYOu8llUxkp0IqGyX/5hShNH9IMzm46fbaIM4KXsG/Oq2j0QDWbnqY1UfeOhVy6LZyPsD0xYd7RO9tRc1hCjUgieVzuZFA2YiiqEUGMoW5GJBSNrUxoTywF6oywIV5GHBVahsYLxkQUC0X13nPUUUdyxJGHU25vZ0L3RKqjI6xY+hjlQoxVH6ouoxRN6J3lya6pZwvVVJuFrkjpjJSuAkwoCN2RZ2KkTIw8XbFnUqRMjJSonlKcOo1J578swHw2AgPp2pWM/uOVmXt50PPF3RM54PQzmOZhagG6rNJpocNCu/G0GU9FoGxCQiuhjWRcNlC0msGX'
'~$b64_logo_beyaz += 'StFKgC9NoOjFAl2VEsnQANu3byeKItrb27HWcvoZp6HZXLw0S3JKc1AkEsgwEsUkakljC4WYzFFaERCX4qsiJx2wjKml9fsnH+stgPyxjiL6+c9/vjh12kH7X/317/31jh2D06zdK9akeqe2VC5uffulb/z3SdO6V1x++eX9AFO7pg55l25W1VRkb49NqNfrk7bvGJl89LRpMqZC200SuOGGG+L7779v0tObth4jrVYZu82nWGvNthNPOWbZ2lXbBl/3vhfFDzy6bMratU8dlVWdezpm3SmZ/IkgxT/V3yjt7eXONes2V4aGNsiuoLtajTNFo1jBja0KnkElxWTMRUNEPhttLvP/6NmFC5nnellQQP25YUYbNqeP5s7+Ld23/BgViFKpDyT4e3bT'
'~$b64_logo_beyaz += 'fwOi41X1UI9LBTWyExNWW2gWingj1gr6hKHz4db+m4qeaykEhQZN/azScI3IIFSf9/FI1f0+9I90r/tv+etQ5SWZOqyhrG2YXGcNZ83aRqJevCQobi9hY5WF9PiL+eaBXrQ3peZFQuOryfIQbZ3j1+o+FYglxgX/UXESrh8X2nHZ14IDcQouG7nnhMyTFEmDV2l2PxUHxgFJLKXYifvid7j8ljwJN3qSAGVO61LclFQdTmpmDQ8RE+HEZeQXM1DT0boROzmjfKKqJJJg1LBGljFstlC0hWBM01J1ihEiY+me0M2tt97G6MgwpXKJdWvWsGPbNkpxRKw+VD8ZMSPOClkjTbq8IYMvJVR0JaOkI1XEQ7kzJjaByVg0SoeBdmsoDqYc1nMRxf32o97f'
'~$b64_logo_beyaz += 'j7Exvr2dkRu/z+brv8NB751PdMBB2DTFANPPOo8N37oKYxzGBoPm0ezsj+AYFqXqlao31HM9nJWMQpfRhSSMsa6FDjxiITaGKLJEacRPrv8ua1atYvuOHdgoYumy5RTiYpi1J3l5rq0uztnIH4taQePQ9FPXwrVDqKXI/u3DnDh17cTDrzqhC9j8R2Q4AXjXu97Vfvklf33RsuVPnhVFdleC7mdJFCpnn3XKt9548cvvvfDC129WVRERffLJRznl9BP6b/7Vb6vDI6OdJjAR9+DfqF6MKT+94enpQyVXAQZ3Z00VeiXCX/zF2e3/2PuFo3Zs75+dQYtmD69YvVM6u9pWn3nKCZtuvH1hdd68d0z71rWfOmRoZGRGHNncRe3Z2JqN8yYiLSKw3UKp'
'~$b64_logo_beyaz += 'f8jbo3tnOt0QCuz9e64gYkqJc4Vd9XhEwHs514cqSXILx6auumWx04Yy0CRUcZjFAFM5+o+CJ3Od1jqiQ5X0KI/zJpRVO1nBNLuEknHVrRTF4x4rM/OJnFbf+tiLwjXireEs4+M4lWpN8FHuqdl8l5uPDqjRCEf9/q/zysFe1MwHt4QF1uPODuhpLj7XBonR5YT4DNILrSiPEW7F75Ld+ayXQyhSFrSLpif4wPo0aKu2qnlmsvmZqkickm4TCvfsDRzaw0KzkHlOzTcusb4wLaFaQ8RmjTbJE9sYw+0G6C8SSzEOBb/PoevmfKPM+qz5oxb9ZFZIZZ+rMR8pjyfSInUZXtKu5uPh2hiLXEUA7XH3BHFmosX6zTzBEBuJKZNQ82GJ5oZUasfZgHd7'
'~$b64_logo_beyaz += 'lVDq4x0ihuXxrzDGY4kzxEDy/pH4NKWrvYPfLVrMbb/+debS74nF0xZHlCNLbEPPLM7stXJdWyQ+EDgy+n3RBFJJWyR01uscMfdMpNLJ0ttuoSYOxFAB2ixMjTz7TS5z+Ovfiq/XMT6lHkfEw1vZ+LPvs6GudP/uZqa84R24NJyTSSefzqTpE0jq/fjYIOopIyQqFDVUkzWj1MRTE0NNFZfVtakGAYUD6l6wxpB4xZtAjrNWaOts5/qvXsXVX/wiNQ2eThZLR9eEBrMv9S703zKBvGRG0g6LGAfGB7WPQtbabOACceT9qTOe7jx87dLulbB5/r77DDaIJbpxY/uXP/OZ42785aJLRfauChAR75yL9t9/v7ve95F3/eQ73/npuswhI7DvksLIlClT'
'~$b64_logo_beyaz += 'RsWYUZTOvUOhRGu1Oo89tnJGe/u0vTmGAE/WapOWL3v8dOd9dxzZZG+Ss6oyeXL3k7OPOnT0nz7zBea90nUtX7bqMJQKwUDB7kXlRpKktjX3PfNNCL3WKI50n3wkBfXOk6apFTFjsdWWnreqYo3FRtZrq1HqnuFLcNih2mg0a3S73NeaUxHtnXrT1E1bqqekWlePF4NpzH7LKPs5U6dxIBFx5CR5sqojdzXZj394LOJ8A33ek54RS1xMtFpX1NLwrjQ5HNnYboXdRqSiFsXdczWnJDvv9APJAr84YLXnho2mE5/jfNos8xsnS5qruoN7Azx5tRUuT97Kd2c65VhHqsHCJ2OVqm+mGmlsDlRVo4TqsKq5dV/6b73Mlz7QEumRih7oMzNraZnD19KB'
'~$b64_logo_beyaz += 'a5i5RFqMHP7319KzNk+Su7s+FjLPv4nrOr1PXq/UQ50ciDtjLvDm+TFk814iwCUkiwTWCBJ51SjTQQa8kTBHNhvB7rSlRMrulwokoWJL8RoMDVVVFN9u1P/717lscFes0wigoNEE1JcF8U/LUgGHpYSSRoobUvE/8+rP9hkz0mfTAeppbrs3jE0j4riAKKRpQuIDsSIWg8YxpchStjZQ6b1iVZGkhsuSmomgYIOnZP76crp/iVDVlR2UBeJ+mHPOsbzm69+H9k5+8roLWHL77SQdBnXBHqxYS5lyzvm0n3gGrloFGxFV2hj+5Q1sXvoI6UTYsfhXTHnDO8BafJpSnHEgU088kdq9t1CzgksdRTWM1lLSBEoCJaAuUPUw4iExgheDw1DHMOoU5yB1'
'~$b64_logo_beyaz += 'DpexMYwokhoSEeI4omItkiix93ixJLUaxhic9yRpQj1N8IARi7WWcrGIV2lsAHziweWOKeFyMHjqoLOnbiz93Wn3d934a5jfC337bmun1/T2lmp2ZOZ3F9z47tT5A6PIpHtBLFHv1Vhr+y9+y7xrYokfv/zyy/uz6g2An/zkJ+7oo4/egcgORKaxqx7+LpZeESFJ0xlU+9t6e3ujzENxlz07EfSqq64qLX98zbRHH1txzF6nD0XECKeeevwTaHnonHPOiVdveHrahg0bj9xLiBMR0TR15qxzTn101qEzH6lXk5q1kfXqCpkhTgnVQlQsxGtWr5tx1x33z/Le7y4BSSvD0ztPuVzyc88/a+mkyRO3K16N2Bqiiao6dd5hrBkaGJx0y29uP3pwYKjT'
'~$b64_logo_beyaz += 'RtbtbaWoquzY0b+9XIj8M3fvuIHB+ilemeHRRDUTVbemcW2Oxgmoi3eGinXU7vg2Fw/M5ZZoUfBLaBzPfObLfObr/F2Y8s7PelD57xZxvlnM89JssX6L11RzJF6DpzFhnTZZWvYtb68Xp3WU9JbdVUJvZcF+TuonOa3jVU2+Xubi/hbpcf7mWEctNbg7xl5OhVMsOjElaQrQGXvGmoxT0YjIONFHyzqwMiN86N4l/FB1GsM5xhdiz2gd1Ko2vZo1by43hzVrgIHS34HoXHqjxZA+exLNE2B6rmCPdCQJogb1GWO/AV1ka7dBQcPETtmaqrv4e/zVjc+6Ldz7z+geK9mdfxoBJN7PjClInRG/RZ80MUUEcZEUrKr/zfbiugclkQmqDu8dXh1OU2bO'
'~$b64_logo_beyaz += 'nEmlrQKZs7+IhOrDZyWlEWIbUYgi4swfXLzDupQKnrI1VCKlbBwlSam4UeJkBHUJjnB6KpGlZC1FE9Mex5QKRWIvnHvF3+JrgxjjOfn1b2DbXbczECuJ+lAUj8LE578s9N3EIHEJC2z/0TdRqxQ7DdVHbyfZ+BRm2jS0fzu2YwJdJ53B9rtvYWIZrBOqQ55J+83AFcsk3iHicC6lpo6RNKHuMrs0UuqiDHvodxGjUiaxZVxUQqISTgyjqTLqPPWg1w79tTjGGtu4OLwqzrtsqoBgrGXTho0MbdlBseKwSYJPtclHUhGTT3pFtLNSK5w6a10XvwaW7BtCqSDnz51r//ID75722tf/9cWPr1r98gyaNHu3uCf2pJNO+MErXn3BfV//+nVP0bqVBK68'
'~$b64_logo_beyaz += '8sr66tUrNx544P4bHnn4sSOsjffsTZn99ZrV66etXb+lvIhFe7izcO6555YffPDBGTt2DM4KvbM9ngd1zpmJEydsO/e8s594eNmykQsuuGDig/c/eOjgwNBsY/Y8ISFUmjV76qknPH7lB/76P5MkfXy/yZMGC5VyEkWRulrNbhsYqhSMKW/atr2zVCl1f+C9H3/bsmWPH18oxP5ZzkOrpa8mqbNnnHzsQ+/4m4u/PTAwPDRl4uR+h+uvVpO6aqqdnd1RmtbKsS20HTF71vlf/MLXL6nV67KHKjG3UiOOY9rbup6UKB5cuGRhvcV+DASqrn6++tgEsncQlWVOxo0lO5wL3zK12+PV3wSwmOelu/Is6wvmws9YvvqapsPZ7/p8DwsK7eI/JSrnp9ST'
'~$b64_logo_beyaz += 'MMKxdRCcNBNSw7VcVVTiVJK1JS39dleVZJ7EPaPHKLKfJ02DlpjGkNZQrOQQm6CIt5jY4x+MkPsBlvFUIDfgTlOxaJiBZcYuxU1ZQDh9XkUjROt3Xc3lu6wuny3yqtP59HlIZtSzsxM0ZDKJBipoEmpeVG7fG9g4h0s9el4kBqdeg0VdPqGdhltMbtkGqJFClEj949/zf3VjL73REo7WP45BO38MdNv6WM9WgQabIpNOKbo2dshKHZSn1RCjkmbCBvu9wWTHqCARGQNIrKCJ8h9f+Qrnnz+X0dFqsCzSzHkjc/8PDh1BwqjNbX7or3mPNYJ1VRjZBNvXIxsexDz+MxhegcOgpowpTUc6ZyJdMzET9kcrU5BKNxK1oQNPkyZdTD3rbGYddYhsXvsE'
'~$b64_logo_beyaz += 'Q2XL8KinNG0qE884T922p5C4DdPRRfXxRxm6fzHxBMEXhNqOTYzcfzNdL3gZ6cAG8COUDjsS56CzCGWv+MpkTrnqGsptETrcD9V+ZHQbJIMwuhHtX4/0r8aMrAGtot7j2yag+5+Bn3gSftIx0H0IVCaTRkUU05yGIOEcteyssl55OFtJktDR0cHb/+qvuPa66yjaAtZnjCPb3DmJyUmzqpEVia1rY983RyKgK//pwxN/vPAn5z3y6PJLeabuS3a1lxIRn6YumjJ10iMf/j/v/sXTT29d19fXl+a9t5a7umnTpo4kSbKpZaiK7KanFdxyvKNUKk0fddXKERuOkMV7mJZw1MEHt1/7tW/Nqlar03bq8+3quTITaGRi94Tlh846+Okbbrqp/+KLX3/k'
'~$b64_logo_beyaz += 'LYtvP2x0dHRKoRC7PSXJ4J0ZcdIpx/1eVZddf/2i27785SWjsLDxPHPn9lTe8543RktWry6+/CUvmFNpq6wU5Hj2bsSQGmMoFOL70tQ/sGrV048Prh3e/rlvfCddvHihAnLaaReYv/mbN8STJk2aOWnapKlRZIerNe2UMDRUdrMrUFU1xWJx6PgjTlyxfPUjg2NJHT3+lt/cEl334k1nje20NKy4su9cYyHNfhMlMlqzWui/hO/PMsRGwNnMKNfi1GHF4EzAgRKJsZIQaYRPDeJijIzg2mzku13KEUb07Zbo7IR6EkgOTYTMq0hwoPSZe17jQ+UscaRUb7qal28JCUR2mUC88adbLUoqiVclMplSa8x4hyyzC8YLEZ5k0Te5pJoZDjthvqhcf2Ko'
'~$b64_logo_beyaz += 'zpyMqdqkmYwbj6WCisOr+92+tmND/+1rUxB/aqpVEG/G9EMZO30lFNkmUvFPOex9ewMb56J65JrTHGnDQFRamKUNy7GwMVdEo4TRrerNj3pYUPg523UW6L5o+3Ym0gRXl3n7BHFnDs8UrUTs8Gs0kSpFSgo+dri1Zd9xg3qZqVbFYDT4JSpihLZyhbZKG6ViKXMFyxJYixPHzptHo4p3KepSRB3UE1QiPIqQgtaAYWITgdTBtaO1fhgtIdaCmlAwFWpIsYy6KoWpM5g59wVUv/FVip0xHUNVDn7Ji4kmdEiyYzNSqanp6KL/Vz8gGRnBdUQ4ArC77fYb6DrjdKS6HV8fojipA+3spF4fJk6Vg19/IZ2Ty6Qb12PSOpKM4LWGcYNoMoT4YdQNoWkV'
'~$b64_logo_beyaz += '9SlGPUYNmBhrLcYEcahahUIBKRQxtpChKB7vmjq3ILFobvbq9TpxHOdjhJnRJrRHMFQL+Q2jzYnjttFswHq3z6NrBPSaa64pVTq6Zn78X+dfOjAwPNlam7Dr3lVrW0m9VxNHdvTNF/d896CDDnhsxoxDng6fq2Zyy5Ndsdgx1N7Rvn7nhvGzARCqKtZaNm3aMvnGn980+aqrroqvvvrqZFckjuz5bN1XJzy2bMWRqloQYXf9t1YzeA465MAVpbbiji66qI2MTnri8TWzRSQmNzDfLTzrTaWtMnTwwTMfJ9FNX/5y39DOx7h48cKhxYsXsqB3QWFox5A+tWHjdGP3ShOo3ntbKhVrxx1/9IquYmXFZZe9ZfXOd7r77l9y992/5OGHH648/fQmKyLF'
'~$b64_logo_beyaz += '5lWx++rTey8TJ0xcc9i0I1b95Js/H21dREH0J2/9/oHe+6NU1IuKaQhsW7qP0sKozKxS1Km3Xvx1gtSVVAPhW9Wrz9j7iWi4qwgiCV6gToo6g3WpOBG07L1WIilEqCOllhjU6JjOp7TAf2NyN6pYL3UV9d/f/SIO3vu5BA9FyVGVVvFyI1EFBxejkmLUZX2zKSKIvpkFhzjcCVm2N9JyfHlSy20tg5WniR2u32Pv3pc+ZV51GuwpitlPJU3zYVvacnIa7KjwfnlDFHlN7/8ub9qST07YDVVJBNHXcc3Bij9W1atILrwQxgAPmm9tMrdLMeqRZCHz6gD3/dEE4j56WGBDsts7qUkUdlLGKAk7ZB3BiVEzz1R/02K+uWM6h87yPvUqEgacCjgcLiNE'
'~$b64_logo_beyaz += '1Or1MMhGFefD0ANrDWJMc8qu9/hMWI16jDqMppCMovVhfH0EUx8EXwMXZsiJjcBXIRlCq0V8ZjCDpqjrQFwZE8WwFSaeeKLKdyxF56R7UoHpL3kppGlIMFoj2fQEw//1XVwEA9XwUasY6H/oDtxTjyNi0GqVUtEw6YhD2Pj7h2ifPpGpZ52G27ACUxtCU4/XBGr96ODT6MhGqG5Dk35Ug/uedwZNBeoeSR0uSdGkjtbrYBLCNiHrn/ngUuKzqlaMxZpw3hQlTROci/EuwOMHtuVVctDYNcucFsaRV1zO4N636k3+8i/nTZr3ir+c9/TGredaa3ZHqhizOCZJYs95/lmLX/eGV971z//8mVW7SVgK1A8+eObG++99UHdTFe00D009Ip1xXJr+bGzI'
'~$b64_logo_beyaz += 'PIF++tMLCmvWrt/v6Q2bj892l7InsF9VTRTZ+tHHHrnBe7f9wGMP7F69bv2MTU9vPjybELFb2n+oMr2ZOLFr/RFHHL5626ZNW1sZnY1eRm+vmT9/vt5xxx3t61evnzA8OHTQ3tD4RYQ0dTJtvwlPnXvuqY/d/dBD/aoq8+fPl76+vtZNBPPnz5djjjmGr/3ntROHR0aLe8FUDcdpDJMnTXn4wCmHP739viW1/MLqYYFdKLjattpxVosTHWkdwbTCgsF6M9MzNcgN4AI7TjzVNlTam+eiKSzQhuVuC1mm4f3oW6YJq0+CtyGChtlJYyqV0A3yLZa9PhA7fEQhdrg7Sxzxm0B337l6C0n8TVx3gJPkhFTrhEVctOkPkAuRW1ZyIXK4jR5z907CljNR'
'~$b64_logo_beyaz += 'O9lTr4lgx/ydaOMc+TBf0kcSRYq/93CWP/mH+HRa4TxDJKmmTtGoYU2aJegxkuom1PpfrT28Z3vsfNKM4I4TZJJDQ08xn9beguk0P7QqoXqRSUbcV9+oX/15YA34UN0Z8N6oGFX1eJ+9g1m2MC5jO4FxgqaKDoJbH8Oq7zBve0juewfjRgA1qskIo/TLJi1opGBwYRT8zwN5lZqq1hVtM9ZgJaIQlejunoC1lkq5/Edk5U5gBEYiKKRQCpMpgtuIQFSH4jDEEZhshk11FKQLmIyrxaS1UTr3n0L3YYcy8OhyJr3oLCqzDietDiC2qNLWxtDPF7D5waVsLRfor6aoQFIwuFXrOGTpw3QcdRS+2o81FSYdP5vkvgfZ/3nnUWiz+O3rUavYUhnSUahu'
'~$b64_logo_beyaz += 'hfpaqG2A+g6ww9AegVpIBMod0NEN3VNh6gHQfQC0TyLMu9z7KMSBrV0qhb/bvxKue2MFa5pQu7bwsjO53+i+FG8BWVhT+uzH/+2ku+9bcokxsqddfwPaq9eTaOaB+6+5/K/fcuuSB5Zv+MIXvlD/whe+YPLqrdXoXlUZGdliJ0zoGojjuOq9K2esANlDeemdc6Wly1btz/BwBzD0bHd94xvP7fjJj3522MaNWw6x1u7N/Dn13pvOro5NRx9zxMZNmzZsO+CQAybc+OObDhgcHD7AGLMzPCm7qjq9Vw466MDVE7s7N95x111bdoaGAObPn6/ZTLz4gz/62CG1Wn3aXgnQs3d6ypRJS+fMOfLJ//r8LSNyieguKlgA86EP/V1p5conD3TOY63RvUhw'
'~$b64_logo_beyaz += 'EkVW95868/ex7+pfyMJnyBzSGicHOrxrDL8Zk+Rojrdv1UFl3TmXu2mYTD7QLLhyF5RG64zmtsQ1BeOKiHgjJqtOVJq0DWlSP/K1IyPESUvl8qkme3Ls9O68EnLUTzXYKY40kTEVYgtWn5NNVLzVOFLx93yPt60NI4A255/Is6TBMA3YVIOk0lLhApntlwXSW/ro80s4+hnTxZ+d2fg618MCq4yc7TTNuxRjRhZJixote+ooYbQKdnFrD2/P4WcJcfgUZ++hz1r/LThN9lrzijV1ovZlXvRlis8Yrk05QG4M0LCYz5NmBoIGh5d83oDU6qrrevjKz8F+aSHzVu7NaJ8IYLNfPjRBD2aE/uxS0ljEPG0Lch+jaJudMDjst9bU5BahnjiO+OrVX2fm'
'~$b64_logo_beyaz += 'Qb9itFptWExBk96ONr3pVIM01KCUY0N7MaJgIzSt4gY34/o3Ew8+RWVkgBIxBWMo2TqlOKVUGCFmPUJMqiUsMVHdMuPEQ5l22skkI0WMVQ44+yTWPLhcp599loQk5FVLHdiqZdvPF7LNwcaaUKsFXtOgWgbrCVsfuZ+u2Qfj0kF84uiYeQByVDcTTj8dN7gtTE8a2M4TP3+QJK2SDm1l+/ZtDNerWeWmYAxpppGrFQZJOh5GOjehnffhS52kpkgVQ+LDBIPG9IqQsUKSMibz7nSkzqM+pa29nYcefhQRy/GTQk0Va/C69I29bbZoeMSBT4rxKNRD92cvCrjeuXMjmDlx4c9+8456PZkSRTZR1T1Wb845KRTi5HWvv+g2EUb6R/tHssSmOy26jWTw'
'~$b64_logo_beyaz += 'Xz/9r+jEE49x31/w09rgwFDZWNkV7DlmQTYimtQTWbt2/TTa2uxu5AHS3d02cckjj51QrdY64zhKdWyDf+fFXjN4jsmTJz4xe/bBa2/5xe31C3pmT7v3rodmJ2lSKRQKyU6Psav2m0SRdYcdftCSQrm4+sorrxzZDYRqatS6Vz+55uQ0dVF2jLK7Hqf3SqFQ4IwzT1nKqNsxf+H8pI++nR9fAL3hhhui5ctXdj2+YtXsvZQgqKraYqG4/ahZc5Y9tHxRtfU8zeFRXfC9BfbGNyVniqQ0iBfanLjmtaU60VadEjmy08gzvpV2qbQSHzKGto4ZIKyirbNKw/Q0YYw8IRtimv3ct3AsfBpRLjhNfnQtb/rxISwzfbvZ9Rvxc4UIzbS+zdEuuT2XNN/W'
'~$b64_logo_beyaz += 'zJjKaTBXzhie7gJuKKpsPVW1npnj54qtlo+FNKtBrxI5qaWiesu+yQPC7LeIoVkocxypAxHTwmJt+jZmQwIVjYiMil+SamWv7bnCGTDTm84iebbU1uHtiARkzKjRIIgGJak3ZPYt9XmYqEBT89uo/bKhOC0YToATxQCHGuy7ndTf9Fr9994+/ubLe0pyEYCT2tYB1pFqVaygJgBlK+4YjTYAUKU/KsUjzmSTPrK+yH9e/TVSre1yyy3Z9G1tqX4tYT5bdxwstiQT9CcaOKqREUrG0GaFig16tjbjaTee9ijo5JyHkkKlBkcsX8OFB3ZAZT+cOCYefSju3CNo33+y6qZViC0g8UwG73uYDQ/cy0BF2DGSkGQmncaHS/DpB3/PrBeciqRVGO4n6myj'
'~$b64_logo_beyaz += '4xWvwogjHR3Etsc89bv7WfzV29EOGPKwLoEtDoa8IVEhVU9CeB2qTyG6tlFo1zzUFIZSGAFGUzITILBi8R7qQIohIXnmmxSXmNZe5qiuOj4uEmu1MUsi7ILC1eZRQWxqbHkQhumZs3eGxvMXLar85byLX7Nm7cYLwoRu3ZPeK18YzdnnnfbQ8SceuW5kZMQcPXv29M2bV9e3b68ld9xxh4+iyB977LEMDQ2JiMTTpk0rbdu2cWayKal0dLbX+/sHMIwZECC7ZvghxhjWrX5q/w0bVndeddVV8eWXX57sfL+enp7S9u390x9/Yu1Ju+lr6TNzo+Hggw58uLNcWdU1vUs3Pr1xxlMbnj5W5BnwpDwbxFkqFTcecdRh941Isi5PemOa+xmEeu2115Yf'
'~$b64_logo_beyaz += 'e+CRA5cvW3VMKxFgdyQQ772dMKFSO2L2oU88tX1dfSL7P6Mqy+HQM844o7Twuz88YGSkekiLwbQ8G2ycVZR0tnc9ecTMo9ff+KPrksbGh17TJ33+fe9aMEe9nppSzYAl3/BiVG19YG0wxfPFz0tLcsoqu+bSlv+iNYG00OnzBNOA4FuKvuZyicdIK/kjW3WdxcZekqeMJn8nCL30Pkv/bZ67jKviQTg9CKW9NObjSFPclc+Uyxb5KFVJDNJq+6XT2HZUqu5ohybNlO4bI3byCQfZpaWRWgvuScU+EhLOfIU9a3uaZA1zpqCTQKtA5FsMrkSaZVuWk1VE8Kr35PZce8vWVHysYhsbGd94X7LJnfnmRmiMMc3kNSav1PLSLSRc16zoFXESJrILwbCj'
'~$b64_logo_beyaz += 'AQi0OlOKJk5rTtGJkZT+/dX65bSPd169u9cRZAKSbNqm631wC1MfdAz1ZbDQQa/pZsPIgNmwDZjls2dz3tHe2Yb6Uk5zaI54ydiSuWmwekeaJniXhhlsRvBW6J7QgQdqabAajfEUxWejcBQxkIplxEBqwiidMCXAYzvhqS2jbHn4IfY72ZAOJkTFCtNf9SKktg2t78CLxRaEDT+4ni1Djh3tEVV8mJqpYL3HRsLTT66huv4x4u4JUK9hRDDdbfjtT4bd4dAgKxb9nvoEQ60A2x2kBcE4sKmQeEHEEAmZPV9GFjEWNTZUow5KXtm4Y5BRnzSEuaVKG+W2dqpJSuI8dRdkCM4H5KpYiBjRmMM7a8xsExJvKSL5YJBmAzysBAZlJIWBvcUn19/70/KP'
'~$b64_logo_beyaz += 'vn71cbfd9dD7MnxnL02JVeI4dscfe9T25UtXTRwYGvFLl6w6K6nXj1EY9c6natQ98cR6RMTGcVQyRrtqtbTY3t62X6XSFqlvLoh7fj5I0uSAZGS0cvPNN+9ycX/f+y6JH3tsxdQNT208KDNu2mMJ472aQiEeOufsU5c+vXXzwCGHHNK17sl107dt236giNkTfJpNXFTa29seP+200x6/8cePDOwsj2iNk046qeOB+x44qL9/YP/gsKKyOxJPkN54mTplyuYjjz58w5LbnxjdVX8vj+7u7spd99x3RL1enxhFVncBr+ozyk9jmNQ9+eFZ+x2+5Yu//GIyZhEVGB3hXHzUCbW6x9iGYVVL3yVfv5CWhJRdStLqeEJw+2m0iHLLKs1LOt+EsRrwpzTv'
'~$b64_logo_beyaz += '21hwZYzKLR/Rk4MLArERU0P9Jd/kkiefbbBpXgH0Yw4DnYM6F6wTM2iktdhszpjzoiZW8auGNSSmJgvTnWE0akupVUUlylz1VRpno0UiINZbLIp78FtcPLAnwsdYVmE2CFX8edIQuWfpQH22YfBj9k4qPgw1Ir3rDyChVRnDIoWc12a0+TymIRLIX3EuG8i4GPigL2malTTeNadeRMYaI4zBA1RFxIpBklTrseDn9/D5Hy1k3maexdQiAhhJ+4dj05bYYJGMEUGNvQcHJ/Nzex/3J1P8zKdMFHQAPvQGxdXTDKqQzFrLNCfe+jDHTMVTr9c49eSTefVrXkOS1CnGMYyO8v1rrmZkaAgvJiRDCcPHnYLzSi0bHhrmrAWhc5sFiQwV46mJsPaxNex3'
'~$b64_logo_beyaz += '1ARURzBJEeISjAwGRmJUpLpkC0/efjfbYqG/7hlWQy0M4Ea9UreGzTtqbF26lP1Pno0bGQyvJU1JU0dU8Ky9dQmr1o4wVBa21JV+ZxjRYH484oVRJ3gks+nKvkbxpKhxIBYPDNdTXv6mi5kxaxajtYRSqcTv77ufG372c2wUU0/TbMCpbwicvfMkznPkBEdkU9K6tkqTaG17R6g4YaOruk0Z6Wi3qaO3p6cw4+Szuv/50le9c7RaO9AY2RuvSZoLrzPfuGbB2c77k4cGh7wxVscQ2pqfjkyeExR16rWg0BUXn1X/tfNziQjU6+mUBx96bMon3ve+0sKFC+s7yxBOP/3c0pe+cN307dt3TDTGePakfxPx6l3U2TXhqdlHz15z39InBp5/zukHXf+d'
'~$b64_logo_beyaz += 'HxwwNDTcnlWzu4Un86LjwAP3Xzlz5rSBmTMfqe/mjJujjz60cs3XvjVrZKTabe1eDY1VgINmzVzf3T1h69qhtfXdQLR2YGBL58oVq44VxGQOcmYPGxVrreHAaQc/ZOIJQ9lK0tC/CVBPkuf5nMurfiypqQGIjb0adSf3jFY4MVRC0lqKZYYFTTpEk2Qr7FTp0mrElZMmGpURJLEWiio66NW95Vu85VdhdMquZQGN8TjoOULU6SSpoj7WjNIv+aloBRkUNVLAk/7+p7w9c9BY5BcDXv35BotREW05lcGgeadPbXACwQu3o/s0Hkf6EP9m/rUtxZ+ZNXHNWIxbx64OoWyyqSSjgrtzX+BQAGd0NT43hm7dbORJLtuaZPNvFd1Fumn4ljSqdtfYn0sj'
'~$b64_logo_beyaz += 'eT6TYd2ysVEvCpHBJpZouiN9AXB9DwvMrqq4KCCQ6Y4yg0MRhQnBZIsqah4AGGU020Ppk5m4MWgXJQcPwhy9vOkoTZtoxAhGIlSrdHdP5AMf/OCYJ//1r29m3d33UG6rhKl2EvwY6xn2HmWJSHyw74pFGqOLYwNdkeGxJ0c4/qmVSMcwmnYihXKw2VfFtk1g/W3LWbO9yqZ2S38KNRUSJBvPE2rWmoN1jz3J/ocV0NEaYiQwF32C6x/hodufYpsVtnjDthQGnWFURRMRqSmkYnAqJMElNCTo7PvUKV4d9TQlKlV4/8fmM2PmAY1z8NGPfozB6gjtlfZs7luraDJ7471yYlcKziN1Txo1i7aWPri3BlKV1ROv3tGvu6cPCiDzFyyo/OW8t1y0fv2m'
'~$b64_logo_beyaz += 'Vxsje8Wa3DnJDQwMlUQox/EeRNuGxvJFFL7em5E5ebVijNHBwcEJjz+xbspFr3qe2VXygPbCbbfecVi9WhdjTLqn1xNm9SmTJ09YMmvWgVt+9rPFyQXnntm25JHlh7rUERfinY/xGQfsVSWKrT/jrFNXDg3Vh+fNm+d2138bHn5P59LHVh6u6q2I2Z2/ZQMJKRYLHHb4rLXOycCd77uzvnOFKJk91jXXXBM/9NDSKVs2bz0ycz3fo1uEqppCXNh23OzjVi55eGl1LIlhnvunk384afkDQ6f6fLK1+AY0KFm99QxdV3MG9hhosQn0NpNW6369Feb0jcrJjzE8a2Hq5ZrRbIatqkVMQcpFL+lK1F3yLd5621x6o4XMS3enr8rqg/Oj3D+zIQOQVjut'
'~$b64_logo_beyaz += '1gSXz8W8HW06rLyJ6zq9JqcoCSpqmst/a7rRxnOgRIlUE+/Nb/et/6bShyhMPAbVwxWXhuJJ89GmTTFDDgmiKhIb1C9bSbRyb/tv+TEZ7+90uKoGgyltckEle798yzuTj9GWpud7PoZETNZpDSNycwccEW3ZRzSRHWkOzGlohLXBsC2okJ4EXP/syw6wkRUbRhh8KqJoRWNribbEBbMu7HCm5LYkj6l3qHfS2L4pmvmTZAkqGyKaib2NMVhrKcRlHl2yhA0bNpA6x/DQMOA57Ohj2J6kJAgpBi829KHEUPWGUQyjTqiqoaY2/MwLw96wuW7YlAqPbjGsebyfWLbjawNodQdUt6DpDvzgBtY+sJyhGPodDHvDkBeG1eiwN1pFgudjLGxasx23ZRVU'
'~$b64_logo_beyaz += 'n8APPokbfJIoeZK1D65h5dOO0YJlyBuGMYyI0VGEEW90VK1WVagBdYS6CjUkJFIVUm+oeWHLSI39Zh7EhAld1KpVRqujOOe46867iCVCxARYUySfW4uIUHOODlPjvGmKT0xjYfCt6EPrwiGsBmVhz7Pu3AXQjY/cUrnpuqvn3HrnA+8TobjvvjlZroqsBqah+mxDtqtbOuZ7xe9tcmuFAkVoW7fuqemMFNpaCSwioj09S6Lh4R2Tn3xi7Ryvukfqff45Mlbqxx53zENJojtOPfWIeOXKJ6dt3Lhpluzl9ADv1La1VTYfcdShK9evXz+0E3O0AecC3HLLLeWHH1464/GVT842Zu/sv5z3pqOjvTb78EOefOqppwbn9M55ZpL1gczw4te8uP3B+x8+'
'~$b64_logo_beyaz += 'ZGh45KAsh+xJfuAVmNDZveqkQ0968te3/Kqen+7cWf+pJ4bneO8P9Pg07J4b9HuajvU0R9S0DoXRMN8EMR4RnyFaPuMNeEW8gvcqXkU8QviZGq+I90IYBA1eRcPfBQjPgTpVdYqIFRsVKccGcY7k6rqOnnMdb72thwV2MX3p7iuhPv9mrm1D9OSUfG5bjqhpI19rizoAIUqpJ4mv3wlwRDYeJ2X0eBE92EuaqqamkdzUi7ZYfRk1oOIN1gisHCF5tNl/23Pkbh4p/nQjcUwQ8mfwpDYckRpJLktRRiMUveO+zC1l75RnfR56zQLe8RCYHxVoiz0+zRz+VbIpQJrhui09yoZ0UJSGVVh+VAajkg2/GWNWlxGGfGYJmZNQJJ/SnkGdPrQTxYjZraet'
'~$b64_logo_beyaz += '6aXXrGZxVcQtsVgM1ihsLM/YuD3cZWqWVKMHvWo+yVkFk/eb1IghK8sDg3LMYDtor7SxZfNWlj62lMjmpALDWeeeRx1IvDaqnrpCzQk1hVEXblWnVH0ga1S9MOSFAW/Y4QzbnfDoEwrVHfihtWj/Cnz/ckxtFdsfW8bWpwdwJaGKMOyFIQfDqjLkCY+RCqMIW7bVGHh6Mybdih/egOvfRHXrdm67t84aLzydCAPeaB2jCUJNA0yZ3XTECyPOUPXBbLmughODF4PEMXVVTj/7bCodHfg0oVwqs+HpjaxYsZJKpR1jI8QY8vFERizGQD3xnNSdMrstpZ66MX23lqkNmbJWoVhYHajPz74of/6KK4pTZ06dPv9z337/aLV2mIjUM1PtXSWWPVZXPHPW'
'~$b64_logo_beyaz += '2M43s4vbvvUARLReT+3qJ9ceTKVSaaigsuTxsY99rO03v7n10B07Bo7aS3No9aq2VCxuOOOsk1atW7Zs61lnnVX57W/vOGDL1u0H7A29Pl/6JkzoWnnqqSes/tnPfjayu/7b7ONnT7zvvgePHhkZ2Zv+XmZe7c2UKZNWH3r4wUvuueeeLX19fc+AdXMyjBt1E+68+/7jk3oyMYOb96IyFg47+PDfHznzmM1f/OW7GwSTRv+tmp6Nt1HYUnkZQ3qTPN/kZLLMyUQU1ERWTGyxsWBiQxRbiWJRG4ua7Gc2NmJjKza22NhiYhEbk/3OYsN9iBq3iCiOKBQKUowLUoytiDfII4j7jGLPuU4vvvx6Lt3Yi5o9ESjyJF5n+ARUZoFPFW9yD7LQ52yO38mq'
'~$b64_logo_beyaz += 'Ey8aGUWXwqQx43GMsecbjaySehpTxV1oh7Us4FlvzFtiPHJHGI/Tu8/jcRDOa8gsGtWhE5cdcz7lxIcNiAnf2f/a923sfA2G0v49TkZ/XZBKyUpU8HkRjzhRm6hIGugBkqJhUzsW1NKUoKJPUUlFojQfiaMiYzYRrQpWHTN4Vml9zZ7dS6KiRSwKQj/hDoTXGax4SZ765cpf1rIC1wOUi+2P1UYH1yByqCBJqEBbyFmZCDvHVSUrWVXBWEO1XuOXN97E857/PLwqSZJy+plnMW3qNKoDg5higTRs4ZRANc1b+BKJEptQ0KoKzocEaY1SiODhNcr5q2u0dw8HqUIEhhJP3qsMKIwYYTRjMtYy6FAg6P41+LelNWXjU47uqRZfTbHA8lUF7l3rGSnA'
'~$b64_logo_beyaz += 'YGp0iJB4q16oakhyiUpLgqbRb8tGjyA2VGZthQIXvfyijF4f1p777rmbdevW0tU5gTR1wdLMtEAxquBTXn6AElslSQUrTegk79s2fXME72TlHioh3vWFD3dd9sb3v2nN+o0vt/YZ0KTsIcnp7ijtf0DsLpGMAeKNCENDQwf092/ouuKKKwpf/OIXa/nfHnvsYZ3XfO26owYHh6YaY5+NvNEq/lPvla6ujhWHHnrQuhtu+NXQ4SccPf2xR5bNQrWIkZQ9eHDml/+M/fd7pLu7a0tfX9/oLuzJGhKGojH7LX10+bG1Wr0z2H/pHhO9McL+B0y/f/LkSSvvvPPO/mdJoHrBBRcUq/1Dkx9f/sRx2eO6PcHLqUtNe1u7P+2EUx545NEHRqCJM82hJzS0'
'~$b64_logo_beyaz += 'anq6qmuZYt1kNubat1bGY+g7RWpEHgepqWjWctPg4icuu6vxgngVXNDaqA+0Mi0gku0uwu8leBdp5l9ft+gGQdar2BXizYPbGXn451w+ksF3pg90b8gaec9LMedHRLGTWk3QKKPU09T4j+knqRWLI1m0gHmjob93vss2DOd5cdnAqFDbNgvp4O2Rk4NyIFGUW8ayIvf4cZE+xL+Nr3YMo8e4UHVKJq5uVD4iee+vAarGiN9gdfR3gTm6L1MdwvX7I9656QL9/Ms6THSJqL7FiBwvmIoQ0Tr9XLM+K1nbqdWGsBWMNpkCzpNSp+ZyCArxanRn4FobcgfNJodnJJu1u1uBovM53y9mMSnV2yPskNViO8aOQsPF2wNmdf+DOyYUpz0g2ENV8KoaTKVE'
'~$b64_logo_beyaz += 'd2JPKfkYjRyfT9OUyEbcfPPNDA0NYcQwPDzMQQcfyLlzz+dn3/8R7e0dpGnSMOwMD+BBUZdd6ZgAaogGWn3dCE5g/ZBnySrlzOOUJBGiktK/VnloVcK2GHY4Qz1PRvp/2/vyOLmqKv/vufe+V1W9b+msZN9IwhqQRSDBUVxBBTsubP40EkAQFLdRfjY9zvzABRkEBILIIqCmRRhkEESWBINsCQmQhOz71kl3eqnuqnrv3nt+f9z3qqpDlg7IDM7U4VN0eqlXr5Z3zz3nfBdC1rpSWXO+h4JeA6zaAkyebMFaQHgeXl4OZIlZC8q3RrMMhJaQZQeV1SAE1lEdDBet1+ScbTypkM1kcOTRx+DkU0+FCUOQcPnkkT8+CmO1Q5hywYbdRvMFzQoN5YxP'
'~$b64_logo_beyaz += 'jQyhrYAQtrB7Lko/TveWVcgiY1LlrwO9wL4pAsy8Pnn/Lx6Y+szzSy7Zq/4bWFvvAIi/dzfcJmrrlh1DN23aUXPssWcTcBOEEAxAdnR0VaxaveFwtixI8kEFoqNODiYfPn55Y2NDe0dHhwhDXb1x4+YJbNnprR5UAQVSSpWdNHncG11d2d79JOv49Unu2LKzbu3adRMwMHV/ZmZBJDITxo9eJg21tba2mr0TaPz9j3/847I1KzcMbW/fM0YIwQMRmLaWZU1l9a7RDWPXPbvspWBvEMPXJ8+ra1vVfTQ79KAoENgoz1bLe3u5uTkTC0XEmwSbmQmIrh42YhBqjeak3YNsdN6bUYY67kO5reU9vAe1dgqW8bOAaMRU0YPtBExAJdLchkG2Ebt4Cpoi'
'~$b64_logo_beyaz += 'LULifW1/ChJONOCFO6qECOD3Rygo4sj+qphHhhjZRwzLloyT8prvjjEoUkGZO0KDjww5ZIpnNW60wwWeGNghSokBeIaCDsXJhUDktzeg+Zuzx0lDTmXWowlW5/Go7KBAtqgVGBHtrYIPhn7lt7hy56GgNffqVtDjoBwsbmvCvF/56JxiYcZbYcZq5irBgCXOQwOEmzUKC5YWLASUISbNrvvsMVM5gRJMPFmymGHzE1tBDrDi+pBcbDbHxcJpBiCx8oAVXGzL0DZ61+uHrSt/U0AeR0Zk9rWLl0j+hSk8p9hjqF95XJS9i/uqodbwlMJrb7yGV15+Baeddhp0TzeUVDj/wvPx5ONPgqQHo50TQTHCSOaFaxiSCRKO/e/4ZQ7BmLWEv24Ejj+cQBJQ'
'~$b64_logo_beyaz += 'ScKSlyxW9DBshUCXFeizwlVxlhC6GhEm8tllLambgQWbCO/fk0J1FWHVBonXN3WDkoQMBLJwSS5rnZiKZoKBa6kWkJNRsyaPBDYwQqOzN41PNzUhlUohm80iVV6Gndu34/HHn3BWMGHoHA9EtDMhgi8Ie6zCZ0dZjK3LIRPrT+avj35piZUkoUm+uX30Z1cBN+0TQdnc1OQD5bX/fvuDl/Zlgsa3ASzhdy97vaVi5L1rDmaLRMIf1NeTGTR6NCoAZJkZ119/vb97d0f99i3bJxaTRg/yeFJJ0Tdp8oRVuVym66Mf/Wji5Zdfa2jbuXuUkPKg8zcisNZWNDTUrT/jgzNWLl68+IDUjA9+sMnfvHl77fZtbSOi+d5BW8HGGNHQUL/7pJOP27Rx9eo9'
'~$b64_logo_beyaz += 'Bzp+Q0ND1WOPPj6mr69v8EHElYugiIz62obNo4dO3PXsnx4xxa27FrRw99beI8E0kmE08rRuRhE1DUy2mKpiFRIwHPztfly05W18Dgay6FIzmimueFxSu4b3J558sEro87i9QZOdZlnDgoXl2Gw5UuqgYugEmECKyexixgsAELtbZIHpCmgEbOioftSvtxa7G0QNGiugyMIuHYe1G6MUOsD5W1zpBacreAlDOsdsJYpo5TE9jYoEnh13nZ89tGpx35VchFgMACwBsKTfu8YHWC14fz9vFk0Y8pgH+eEAuRDM0im/OMs42qvZE20UlGXbaY1Y4SrSfQN0FABuQpNsXdOaG0ZfepKo/DgLq90LsbzfYiNQ8SRzTxeErbQMA7DgiJHCEW+E4h2ELQgt'
'~$b64_logo_beyaz += 'x7B3rUM8/PB/YObpM5FIJmGsxQc+8AEccfQRWL50GYQQ0MyumUERwc/J5IGYWFunt6xAsJaRYQNigg/Gkp3A1i7CiFGM3j6FF9YYtAtCLifRyw6sElpiDXJ4sNi/ip0umoCl5XsstnaVo77Bx38u3oVdzCAS6LFu1hZal8w0w/2b3FfDrrHMkRSNiQbxxlr0BhnUDhqEpqamAldEKDz51NPYtm0LylKVMEa79Gjd/I0YMCSREMB54wwgJKTQeaIoYi1LKgj1OWdY8cLEK27OcRMktb6lRSWumTcvdf45s87ctnP3pyKNQnkI8zbeT2uR38Vk1w+ooZTktrb2qlcWvTqo6cyP5wWlP/OZzySffvrZUV2d3Yc58MbBwSHMTIlUctP7Tjx622uvrUqf'
'~$b64_logo_beyaz += 'cMIJlb+4ae7Qvt6+ocohQg9WvTERoaa26vVJUydsa27+t+y+2odxS+rm637oPfDIg8Pa2toHKSUPpu4fOxygvr5246SJEzfffd996f3N95qbm0UqJWufW/Di4TrUFcpXIRjqQBW32ywkMGHMpLW5tp6uusfr8vO3ZwEJgg0z4QnSJAWT0SAhmQvoSC5SLYkV/Ild08mAngOYZuBZOR8zzQAbAwNuVb/VK+3QTQ/jSsjCTiOIoQyjCUyS3MAociOA7WfFA6vgKQv7aisu2QowNaI1tsc5jdh30puRjxxHeBUU+QnGcyQBCQP9UouzABow4TqevzH4A86NLU+5dwKRRM6/gPu9dDJEEHrw/nqo9IB9vRfRueY3Gm1YRu/AqV22YlZAuHWdiInkBe35'
'~$b64_logo_beyaz += 'yPKo/1JDAAsosmTfbGC52f2oZf92OVPgkFmhzD2Us33fsdDlxT+P25S7csvWDUlOeJZhP0kIwwjq6dqtbArlPAESInb1zuvGSaHw8MMP43vf+2c0Dm5ELpdDKpXCl78yGxd/6WKUl5dB26jtwogAF9FYMQLRWGYKLUMItyPKshN27sgyXtooMeoYwqKlwOsdgE5I9BqJjCXOWQEbAVlMpA0n4KTmAYJPhCyAX/+tByOWCTy3OQvyJCwLZACHiESM+iGEcK1K7RA/ZKKdUmEc7Vy9M9kQF1xwAUaOGolcLgel3MjzNw88gISXgud5hVkGM6w1EAT05gROatSY0RgiCAlC7AMCSPk8TWAB4yWejviYb/1ULrk39eBtP5m28OUV33TWRxjwjtexM4j3'
'~$b64_logo_beyaz += 'PYIb6FiO9r0lHKAZZ5RULDNXZLPBiJCz1QB2AKDq6mTdG0uXT8pks3UDERcmcvJXw4cNXjt27GFdd955f/aEE44dtWzZqmlMVAHwQPiARADGjB7x5pAhg7rnzp2r95XwoxYqNYxuSC5/Y8UUZpsgOrjDOLv+J8ZPGPNaXWP11gPN926++ebyTZu2jNyxve2IfuKD+ytdnIGsqKuqNoePmbZk2aq1PS1o4VjodyZgZ9pmsdbHaSALp8mSFwjO77P689uIiUhqBAGYnweIZ6LZzsfp/E43N+9G5Plvgk6RrFQIkwORinkbtoi5zpE6R4EpYBeCgRm4RraiRTeh2Qcw07pxYt68CsRk81IsRe0W2Cj9yQ1NmCdrsUc0o5kPfs5QLWgJzsHcqYJwAnNg'
'~$b64_logo_beyaz += 'QKLwkeDYOSCudBwDQrD0AF7VAxuppbTwoW0GmsWBEu4UgIFlRecZF0bFULfWve43haPkaAEmptuOs9AQILJULDPm1C+puMZlWEESls2Cg/nnqQIUlOlvmhadJma/AOahhZ/3h2orUncbtmcBliws2LqWmmABJseii1FIAuT4EcKtFmVlVdi4aSsefvgRXDRnNkAOcDFrVhNu/cXteOXlF5FMlCFuExDF0FA3XNT5vTeBLeCTk1kKoQDf4E+rBPSjAgtWaHQIAbICWRacsw6pqVnA5DGcBBm1IgQRhRAgCSzcnIM1BomEAGmCFUQR/J/j1mTAoHjmZiOASTyYjpdrKSWCXA6jDhuNr1/2VeQyGWhjkEhU4Jmnn8X8ZxegoqIcYagdsT5amYw1ILIw'
'~$b64_logo_beyaz += 'gcWXxhl4gpELDWJFq5jN6XBYoAioqUKmrUHdoPlAF9Dav9XT3NTkY8yEYb/8+m+/mcnkJnhevwX2oFYqWpu8qWSxxTSY953XaP/78/xOtkAjsQfIhv1al0IIGwShWvLq8nHnX/jZhubm5rXbt2+ndDozeO26jZONsZ6UUh8sabLr2ODIo6duJVLpIUOGeHt2d4xs27nrmMJAmQ9WAUrlqfQRRx6+buW2TRnsQ54rSuDc3NycUIqHtO3cfTTbATkcsLUsk0m/6/gTj120devu9n1VOHHCO/3004cufmXJlM7O7olCCjuA5GzBUDXVNeuGVjcuWfLGil7kpW9d6+6S4b86jK051iJgcIwjFBRDtCPpqYLON4glK8XEq9IwK9/OQvpfGa2YZZswT7Ld'
'~$b64_logo_beyaz += '8yHnesB5XTNDRR/CInNSAiSTDpVVTwPAJAyj+QAIw6YBPI0RGsd0zjvUxYmGTDRDEjF2ngmAGR0tzAPdbAYfwk/KBcz1YFnJ4ICgJaOgOSn2ugAtmCV5zBwufBRz+g6lWixu5b7dV3kg0YRBnxdQ00OExj0FKlA0opkvFRvEAkpzYAzsYwerSFXhQWaJVsAQxF0ALpuO6d4iLCr23XLvVqb6CZHsfgOkpsHqkEDScGEnJyOxFhu5vTqxVQKTgCSJ8mQl7vzlvTjvvC9QIpmAMZoTiQS++e1v4pyzz4ZnbLzzzS8D8XyLmKFBRfrzLqsLKyAFsLqL8NozFqmEgKechJaJKi+XnDjPnHdtQILkWIRUELOFVA6wnNUWVggwC2gGAiYKLbNmRhjN3Axz'
'~$b64_logo_beyaz += 'pGDCkXRWbG8v4Hs+etNpXH319zFs9Ch0d3ZBKQFrNH784x+jN5OG73twKNpoySOCR4TeHHBkvcU5IzSCIKre8grchfOPc530oCx5T1V9f+2u4vZkbINzzbzvVP3girs/vezN9WdKJQ4pueVygZg4aexfx40b3daX7RPCRk+fyQop2LKlOJ0yiERe8CKqK13p6USNnU8UAUiVlaVqVixfNXX9+s2NnrdfRZO3ZBprLaTCkGy2r76jo0OedNJJqR07djRu2bxtHNHBiwAC2FgWqVQiM3nyuG0dHbt7Tj31fTUL//ry6Ladu8ZJKXgg8zdrGBWV5VuPPObIzS+9sTETIxP31Z6cOXOmWrTotZHpnvRYHFxCjIjIMluqqqpcN3Xq5NXPPffcPo8f/31l'
'~$b64_logo_beyaz += 'ZWXtm2+umZTJZGoGUsHGx6quqF46tG7E1geWLQjy0xBcI1oIrPeIY2B5cNS6E8y0l1QW8tjAeKInyYPh3KK3t5D+10Usz6XQPlYTjgFbG+kT9t9aFVWogmCJpcfAGo1wCVBw7wbE8QrKz1FfIBABnVGgM8sizc3IR09oylkwZn8OczdYYAmDQoLQCoZCkCRYYQDhdIEFCYTCgMYC5mKCOMkgCAkkKe6XA3nXAstOip1ATFHviyGeensAMuLP4sZxDL9CQdgQgIUmRysSUrpHJAlDxkn9STdUITJQIvo5EywLCHYrbv7gniU+FTBfNwip/4VRZKRL8UTUtQwlPGXIvF7NVS/uoxDbd4KLLDKQs3v+kFD1ZyUSEwYhs2jb3oP5LXghM8JOu0eQ/Cmz'
'~$b64_logo_beyaz += '5jwJz2kw5VdhWcRA57inYQnlZeVY9Mpi/OrOX+Oyr81BLpNFmAvxybPOxFlnfgqP/PEPqKmogzEGxTj4vGJCNO/K06AsoK2r5AQAmQSyDGS0gI0tW+DQlsa6JkxcRRgmGHK7A4r2Vyr6IBqSMNaxiw07tRPDRExuu2VtRLgu9GryPA6pJLq6uzHz9Bm48IsXQGsNP5lAMpnEfzz8CJ748xNI+Enno1ek50uEyP2c8b1pAap8IBNayCJ49j58WwSzgFWJP+xNCSGA35jXXP5i60tHPvj43y7TxgglxYA41kRkw1DLI46YvOin13//5wk/2cnSZiuTyZxSSQMAIULy4HGIEGEIKKVYMbOnlGWP2YfH8IlCIuHDQxhqkculvZ0791RrHY5+5D/+fP7G'
'~$b64_logo_beyaz += 'O+cNPsgJ9UtyQghs39pWu3N7e8M/nXRS/eAxY/xXF70+oqOjc7AQb1EGeUsl6Hg1lsoryndMnDxx24YN281xxx01eOnry0flckGN8qQ5KAIzSl4TJ49fdfLJx7V94hNn5/bVYosT0syZM1Pf/Pp3R+3cubtKKWWwf/udfGIEgEENDSuOnDx59ymnnLK/4/PtF93uhWFY/eKLi0YaYyiyCDrg+VtjKJVK8lHTjlm2s3NPd+vylrzs2bOuuWH7guBUQMWiIiJGS/fLAe4u7FzThKP6CjwDi/d0xO1JA5ykWFUGyAX959FceB/yz5vYd+7dL7bisnQzmsWzhfdhghtbEuddA6IZJXNRP7dIfIahmSDrGOJWJptjthpkOHCUacGAdFt8I5gMDDMJCMEQ'
'~$b64_logo_beyaz += 'MAjDWPm3uMNVUP0odFsEScUIOwT7C9w6PzB6QKzd2YQbZ1jyHgLYy3Hg1nnXWhMEQw7XbUUYvRIWIAEIy0Sx6xZFy5T7zhZGagBJKIQI2TJYxIRO5n4MHeq3DLAV5JFl/UDson6gjZTqf902ixfQ0nGivODPJjSjAGwDmgmFVoMFQF6A+7Ievk5CDWU2hkCSIyWTgupqsUId8khIE2qUJVO47rof8ZlnfRRDBw9BNpcBQeNnN/wYixe9gs6OLqQSiUhwmGG5eC9FkRxCTC0lhE5HlARx0YsRjV+j6YGxbk+DaIZWADzHn0e32w7JAUssA9oyDNhVgZE+ps0PpSLUZD6FRlKnJBDqAMqT+NF118HzfQRBCKUk0uleNF/TEvfb8gk3bsd6QqArJJxx'
'~$b64_logo_beyaz += 'WIhzRltkQ0CK4uRWJHHk6NJWCCitxaquhmFPAZ392pMXTZ/uTZ0xc8hHm679RseensM8KQ46+4kXziAIqbGxoW/OJefO27l7+6o//OG11eXl3ay13ucFsno1UFlZx8Dyt/xuyJAhBAB1dXW0YcMGHHPMMdWTJo2vD4Owna1lCHkIO0pg1672qr5sX21a2fox1V75yy8vGZ3u6a32E54pujJof8/NWsbEiWM2DBpU17ly5cq0tTxyzer1oyMLDLuf+/czFpWewsjDhq+Qkrrnz59v9jUfKzqOv3L1ujHMVhAJPYAKSxLBjJs4ZolMpbrcx33f9IDDPnVYav36TdVtO3eNjKrlgwtMM8tUMtU+eeSkdWt3bO03tJ0J2JnnNPsr/6BPiriYIuIeEcfG'
'~$b64_logo_beyaz += 'JSzQTzWS2BJIBRz0KOYFB0K1vbeCTotGOvmFuMgIOyp+0E8vGIzIHgdiZt5LzQ6O+kxkizdreVX8YiI25alQkqAZbm1nQiIvNI2C4wLyyjBkGFpHI1SRb0qyzT+Oye+q8vNSm0RSGgof/y1mb9uf4PS+2pLANWjCzRVMuAGMWgMdECA5QjCgWHDU1asxL9p53UZs6FhjNK9R7DiC5KRCmA2F1uk2QexNB8hPQTgv3mUIyjPItgnIewDQwRL2XkirFgZA3dTxSIq8BvezfvYNDDTJ9WjdOYKOvAPQ1zAoFBASFPmixbVWNJiNbe7icssaRsJLYOv2zfjB1c245767oG2IbC7EuHHjMPeO23Du586H8n0gDKNKzrrqKRI0Exwjk9z8S7gPS+TxQkXs'
'~$b64_logo_beyaz += 'd4rtVty8jIt8p6LER1ww95FxO5RjuRjnRskcUfGj1lsMx+ViQdh8+5CR6U3jpz++HtOPn45cLgtAQCkfv/jFjVi6dDEqyqsQao28HiM5EwcNiYSwaD5SQ0kJHRHCiwt3puIdNJgUYKBaB7esSBe1JwkAbn/lnsS3Z19/5vI1mz8mBYX81tkM7wstYq21yWRCffgjpz46YdyIhb+6t/XNuXNvyv29lpV77rkn9/TTT28aNeqwLZVVlWFPT1opJXFw5CKTEMS5XK5q4/rNQ2rra4/u6ejjjes2TyKiJKIx7QEXd2spmUzw9OOP2hhm+toGDx5MW7ZsHdTW1j42MhQ5+PzNskyVJXqmHXn4ujVrVuYOgADkyy+/PLFly/qGHdvaJoMHKg/JIplK7Dj+'
'~$b64_logo_beyaz += 'uCNXvL719XTU4t1n4jrqqLH+737z5OCuzu4hroI9KGjHgkgk/MS6cq9y067cju78lRLNW+Y89+vxjL4jos1roanKBZU+UfwBYocuNKSXjOPZ6xiz8wIR79H5m5mB5iTDHm8chJ7y83N2s0bKK2q4ugwgpRHmBMKXAaARU/kaNHGL4+NU5bUri2Wm43ZC8diNCyodBlYot0Nwxqeg6H0uKHXE/X8m1yaOhBFhmSLoT9yRsvEJO3q5+yAIQzok5pujtXyAM7FW0YIW0yRuukJy4pgQ2awEKUu2QHiMAYXONSKvsc6xAEiMsmVydV20TkaeehRVxkTsqj6i/v1hitbdGKUbARVZki8MBT/5PV+2w1VvB6aH7GvB4+XZRzctCh96tbj2Kvp4MADyvNRt'
'~$b64_logo_beyaz += 'ZNUWBeUpUlbBg2QP0vpQUBAsIFhCQIKgoi6HACygQ4P6VCMeuP93eHDeQygrLwcJiWw2i49+7KO4uvl7aN/dDqm8/FvMzDC2oP1imfKVlWbnrxYwEDA74jWAkBmhJdI2Sr8kIgSkI2fnDMMBUByyUkMgsEBgI9HEouPHCdJGLU7rBBWjORxHxCoPvb3dmHPRxbjqqm8gk+kFM5BI+Fi8+FVcd+1PUFVRC6K4s055oVxBhHTW4pLxWZw8WCAbGCi599wl7kkTiIiJIEMj00F53T0AF5O7ef1dFyYW3ffniX+c/+qlWlsIegtFfH/wdKu1UaNGjXjh/M+fdffTC15ecdNNN+UOBe14sCQFgHt6eraNGDl8ne976ailxgNB00kpbWdnd2pXW/s4z5Oj'
'~$b64_logo_beyaz += '29p2H7VrV/u06KIQB3qORGBjrKisqmifcvjENVs2bm0bN+6w+gXPvjimo33PSClpAAooxNYy1dXXrJ80aczWJ55Ynd7P/I0A4PJzz00899wrY7u6uqZBFGSI0V9FtP98zzIGDWpY94EPnbLl/pvuz+1vhgaAhg2blHz99RVTwjCs2Af/jfZVThKAieMnLR3UMLjtW9dfkImv8ya0ChAQpM0pkv0qgHTU/Iqcugpa+Pn9YzyFIgUQPdUCsrPQKt6ryS1GBNahYQqIJxkOLUct2OjdoYKAYjwLEixJCQCry9D5ZgxSofwiyv36abSf2j+etefVPRjQsJG4liXLVjAbcgq5TMQgJ4lIRQAzEbWDRWFj3U/M2bBky5JgEkhKC33nb3Dx3wbifh2/Pq2Y'
'~$b64_logo_beyaz += 'ZZpw6xQwfcsg0ACUdchPd4uFId10jMCUh7lHNyIWFL8sDoOxl1p1pPZiqejSKUyeIm0zm6etA0Z7SPga2b/ttrtvjs7zoM9HDGTu8ZYdIJrE+t4XdxLUv0hKCMHSSlYsoVhCQkI5bUq47/LJjjwIqNhZHSlVjm9+/dtYv3Y9UskkCIRMpo++cdU3cNGlX8GO3TshBMEajlRCQHFS0XnIv4AhgoVw/4ZwczM465qQ2RmRumRF7ivlVU00R3w2BgLLEXEb0BEFIO8SECvFRhBipgKx21gLpRR6ejowq+lzuOnmnyMXuHVDKYWOjj2YPXsO0r1pCCmj8lvk30wBi0xgMKE6xNVHGoRBNMMsckqm6IKLl1/LbKUHYYR6sPon21ZzMwS1uG3c9OnTvdGz'
'~$b64_logo_beyaz += 'vtjwnVse+WZXd2a8EKR5/+91P9a+tVaVlSW3f+bTH/lJT2f70quuuqrjAO23Q28KRZ9mz/PapZTbhJQdRNhX9cZ7nVvhQyuFzAXBiDDUozdu3DK9vaNrmFLSHly9wyGOG+rr1gwe3LC2Y3dvF6Q/bPXqdVOstVUDJUgzM4YMaVwxfPjQnd/6Vpwg9j1/GzZtTNmrry6dms3kBgvKIxzpAAhPEBEG1detGD16xO6bbsr7s72FhzhjRrPcsWNzzaaNm6ZZy6CDW3izsVaWl6eyx0w58tXNW7bucZ2sfrN9BGH2NGuL5icsop540dtCNvIdY4BYas4wrH7uvd6UjOdvUoj3C/gJdpQQFDI28m7VXNRkE6yYmf92D1qykVAxN2FW1BOW3ZSfx0SjmeiC'
'~$b64_logo_beyaz += 'o37+UW50xdG0nRDtVCO6TIyCzI9OqGCwKuPdT0Gcr+gckbeYEa6BaBQr31K4PmBztavMByTkTMuxnJrQJEHhDQKq2sJYpoKEdtxyjckiFuQ82lyXkeJijAsXQbSLj7cNRWfNtmichb27nnFHkMHWCEiPyfYQ88Xz0ZI92Eb4YAnuIHdstQDEoJDuFiwXKEr6knyjyIMgjwV7EOxFCU5BRBWd056OpH7Ywvc8bNy2CRd/5asIggBCuDleLsjSjTffgNlf/hLau9oAGVu8xyU5xdKu7mtMvs4nLYK2DsqfVx2Jfm9IkiVJEAJSSUAI0pZJRwoloS3cNKIWJYr4bfF5xCU3M5RS6OruwJlnfhJ33/MrSCmRpyMKhUsvvQyvvvoyylMpJ8uFeAAdcd8Y'
'~$b64_logo_beyaz += 'YBj87NgQdR47rUrqr1Ycd0JFhIkiggiMzGa86p8BjNblhcrglVd+mPrnK+7+xMoNOz4jCAP2eItaeHzSicfecf7sT796yhmf2h6h+v7u85QVK1aEI0aP6Bg7dmSbMRYDfQwhCLlsQIsXLa0SgstXr1w7NJvNKCEG9hSlFBgz9rCVFVWVO2WF9BEEDRs3bB4/UDKytVYmfC9zwonT32xv7+6O52P7voaapDGietP6LUeEoRYDeY7MICkFjxw9dDFQ1oOCPuRbZpFf+MIwf9myVYPa2trH7UNgmva1b2UGlZVVbBk5ePya11a93oUiGEArmux3T76/NrT6eI1ctD4QuP/SEy35Nup2MgtWksnuMMi8Hlc379UElydKM07jIufwIqHE4lerSCXZEkDP'
'~$b64_logo_beyaz += '7d3Mc78JXxJ5A9aCvBfndcZj8WY43Ze8fmcRJISchYjNv77cr38WUemJwXtBSWw+yUlE2BkWHgiBZXvJw7i8vXkvhMv+W5PzRCtaDcSMCwX8M0JkAwbL2CUiP5x05OSo1o3xooWNuEuEFoi50TFYp+jK4CJJwyL8eZHGZL6Vq53QttSG7ZcfxJWvuVliy4A+Y2+3lcBAMxZhUZjg1NcVkr0SvlDwWcFVaS6pSVeDMjl1fIjIKMF9tcyoKavDn595Al+79Ep4vg8iciz/0NAdv/wFvvSl2ehKd0BIEWk4CmISxEzELPIix5oZ2jowSdxeNCBoC+QsI2MZfaFGW/ce7O7Zg46eTtrT3UWZTBYgx4/TNrqxa2+afPKJHX1F3pIi7q9LKdGT7sKnP302'
'~$b64_logo_beyaz += 'fvu7B+D7vhN8JiBVlsLVP/gBfve7B1BRXolckIO1xo2Vo7fUI0I2AC6baPGJoQZ9AUOoSBRF5nM6SIIpVnhiGCUhAyvvq/t522vcDDErApfcePlH/C2Prhnz7OJ1l4TaKCEGnJwMM+TYsSP//M1vfenRf//3u3bur4J6p11KALjqqquy5Ql/V3d3z9aIDD3Ax3Gvf1mqLAmwWLp0WbW1BxT+5+LZFjP3jhs/dj2zbB8yZAjWrN9UvXtXx4jIvob2s8krBneIsrLU9vETR69va2vrOtCZXn/9if7atZur1qxeN/atJo77rqABFgnfbzv+xOlvbNiwIXegDedFF12knnz86VHdXd0RgvQgFAmCBRgNtfXrGyuG7Nzwwiu5fq07It69qncSjBwtSGqR'
'~$b64_logo_beyaz += 'X2bihMZv6bkxW+u6MmJpK67Y5Xz58F4FmJBTDrm9mmGONhy43Vu0c7WRAlGe+8Zxgw1KI+iQ0POLk+S8COAQWDEvRN8uwcK3bE2/JBQfNz/UKEKWx4KoXGzoypG3Wjxkd78wkecax9UzLIr9lpjZMkhLJHwm6smK8Nx5uPSJyOx1QMCSVjTZL+DmUZbtv2kETgy8GLrNBWmJfigTipOcLZJtjH3hbOSeEKXoYqpJjFAtaJmiqFK0YDYeJxNE1GFhzn4Il7cO/PkceoKj/oz2Fgs0yTfD5xZ77P+rT2UKrIywEoIlF8/f8tY6UfVGUaIjSMACdeWDcfudd6D5+y2USCQcWZwIYaBx55134Kqrvo2udDdCbSCUF83ACJYc047JzeNibyEdV1/RbC00'
'~$b64_logo_beyaz += 'jFwYAoLwiY9+HJ85uwnnnP0ZfO7zn8P7TjwRxtiot+34erHkVgw20czR8TkvIk2CYKxBurcbF82+CL/5zQPwPQ/GaBijkUgkcdNNv8C//dsPUV5WDmsiN1sbJUcGPEHoMQonNRr8v6MMgpCdWREKYsBMLq+KwgDECoIItNwlRfkPiz9+zc0sRr72eCoYcdyXLHlHsDVZIhHN68hGFcRbWn9E0MZYL5n0N33zW1/5edeO7vUtLS19/PbElw9hHme6JkwYu0kpScUd4OjG+7sJIWxnd7dsa2tXHe2dZVIJkxcvLdz2Po5lZiRTyZ1jx4zcsOXNLdtrGmuqVq1aN6ivL1Mf6XLygR6fiAxbttW11etHjRq+6YknntgTz+X2VWGdd96H5Z8fe6px1672'
'~$b64_logo_beyaz += 'YUKSZT7w+QEw1rKtqKpY88lPnrH52muvNQdI2gRAvf7amxPCUEuivD1OcRay0ftuHbeOrfIURgwe8Xq4R3e0Lm/N89+ejYB7mZ7gKMnSExAhCcFu+sb5yYrrS0Rfma3zBROwZJ9zVcBUeo8mt7w9jkXvBLAdztChq0LjFGOj5dZGuoPWEqwWUEygha24cpNr97nqgUDcjGbxEOZsNxx8jQAr4fvMZGzeISHq41KEZnGGKcyRuQIIRX0ca2O/Uus0fpw/j1s5mMAWbG2sEc+wht3jsIKnfEolQLxYc+6DD5nLfn8oXMRmXEMAcUj8L5LVEAsTRkTHotelkI4sxc/BsrU2kuDl6HVj68Qa2RKsJaean78RcfQza0FsQWSd24R7PkyAhK98SnoW5knN'
'~$b64_logo_beyaz += 'esaDuPzRt8OtPJQExy1osf2TXKsBmuTUoOEnZOn3ihMJhtIE6So28qDIc21KVlHb0t0U3M8lPAij0Fg+DNf9v+vxo2t/hkQiAWvdehDmcvjpT3+E+359L6qqq7CnqxNSOYPQqH1C1kZIR8RgECIHRmEHxWcLbTT8hI9bfnELWh+ch98/2Ir7H7gfl1x2CbLZAEr58SoIwxF+KSJ0x1JjNuo9e8pDurcbvq9w26234fY7bofylPuYGotEIonbb78DV1x5JcrLqiPNFO5n4y6I0McSw5MG956oUa6oAH/keEXeq4RwCc8qDzIg+aOyuXs2ocnN3ogIaCGc8JPHjmocN+3L2UyWgiBM5YLAy+VClcsFKghCGYFF45tghjCG/UTC6z3qmMN/NnXC6NdO'
'~$b64_logo_beyaz += 'P+usDgxAbuOdAk2WL1/bcdIp71tQXla2RWudYIaCkxFT+XPk/jdmVkQkVq9eV7Zpw9bqrs6eaimlx8x+v/u99eZZy6Kupnrp1MPHrnxx2YvhkLp6+exTC8dpbZJEwgPIi44RHyf2rpMAJDP7QkoxfvzoV6uqKrYWzcf2WTU2Nk61Tz+zYGwY6mHkhlhq72MW35jheZ4nhg1tfKW2dljn3Llz93sxN89olgDUxs1bj4pg237x+xq9tzIMtcxlczKXy0lr2bfGBJXJqldqBtd0FSfjWEvQhPpktyfXHrP1CFAEkpKUlFDSCeNJKUlIQUIJEklDOZCQTxVXN+/l+RsLcaJEIgWQFCw8YlICQkpIKaOvAkIRCwUmX8ITDJ4fIwz74c6jNfH3uPK3AbKf'
'~$b64_logo_beyaz += 'YDKvKvL9BKV8Bd8jkEcgJdgdjwAlIdzrB5KCSUoIqSAkgRQxKbAs+nuh8ucSXRsEKAGhFBKeTylPkRAguySk7Nfaufu0h3Dly4eW3BwA5Rzc+EmALjAUWsEi6c4lOg8mJYikIHfOzgiMpIz+HX9OwFCCSRG5cyeWilgqwVIJKCVYumMh/plQkoVS8FQCKc+npKcgDJN+UVN4fisu+/BDuPKNtyscoAZSugLE55b9bKgH/5iWvssem4d5clb+wVptK4Ap4RlzpG/GAjg25CAnGR4gYWEgIGBhYaDd/Czq1shIXIZhwRaoLa/la773LwizWVzd8j0YYxCGGjaXxRfO+zymH38srrjsG/jzX55EZaoSqWQCWmsY1hTth9wcL0pG+S5DXPpYi+6ebmit'
'~$b64_logo_beyaz += 'kclkUFlZib6+Xpi8dQ7321LHG3MmQApySM9MgCDsxYc+dAZ+/KPrcPQxxyAMg3zCTaZSuPHGn+Mb37gKZclyCCJHdeACXlgKB47xjcF9J+YwvpaQyVlIEbWrDYhkQQapwKeB8QX8bChe2FPd+Atu3iLQUuC9XcPgHS8EWd3X/crECYeV19WUCd9PKBAJEiRy2YDWbdhMBOdKy8yspER9XfXKD59x6n0Xnv/pv/187q93Ae8uVTeueJYsWdJ94oknvvyJMz94xQsvvvqFHTvaxoa5wCMhRTRSEP1IERGatry8TJ504rFPr9+wOQTxIE95zJG4cB71VzS+JJAxxsjGxrotl39j9k3dmd0rly9f3jNoUM0OIiyVShwuomESWAgiUhy5+SJ2EwdpYwyN'
'~$b64_logo_beyaz += 'Hj38uUsuu+D+V155bWvRfGx/i7qeOnXy2vUbNi/KZnJlkiSYWDosAReGDW7XbsJQ2/HjRs3/0bVX3z73mrn6gO/DTFgAubrqmvk9nT2j3ViEFZgECdePVUKivmEI1dbVCmaLTRu3BEMHDbvvuKPe99Kf1tzfV1wNtmKW+dKJP6rMLvZGWA63EigLGAGOpNTIEoNlAQBOFgRNgMfM69r1nrelc/jfM3+zkyyFWwD0MkgwjIgF/505J5to7ywIJDQyTMxP7y+Bx0muBV//03S+/S/joD9uyXzQgo8EeJDzuCsazkUtvbwBSaHWoL2nuTZWPYy85EAUMkyO2PQy2TUguRTWW7gWL7+0iOeGhYQ14GRALWjhT+D2Mqbs5yzrNyOAesJtlqzgPFVdRNAD'
'~$b64_logo_beyaz += '6/5HFBG1yNgIxUxEMjK5oZjRbfOJhBnOxT0eeFrABgD1WuY+kF1viV+F5ecexBVL4g7oIT6ft7ZSDvY3DMaZQ69JjemY9iurcd8tpunRZjyjWnB61BZpFkCLPco7c2rAmWcsgjqQZhAJCwPjainY6GZYR4BT5wDMsGDBgHBj1PbeXbjg/PNx0y03oLyyAtlsFkRAIpFEEAT45R134Yaf3oh1G9ahPJmC9BSsNbDWFChpXKR2DobWISoqKrBw4V8xecrhyGQySKVS+NWv7sKXvzwbVZU10DrMA6niVUsKZ1gahCEymTQOGzEK3/v+dzH7y1+GkIRcNgshJCWSSQaA7/3z93DtddcilSyHECrqlRfR1JkhpEA6ZNz3vizOHc/IBAaeKOLpUXRpKeYi'
'~$b64_logo_beyaz += '2HE8+AgDkZxRfkfm5WLkZAxQaJ01IukdNqXho+ddWpkJ2c8K5RurJDyidNrQ80uWCCF8MsaSIE+rRCI4p2lmW9/unj3f++mvMnPnzg3/i9cdsWLFivJRkxtrHvndk3VtbW0JKaWSzMpaoaCkEL5kGwQEwGqt0VhXp4856vBdf1u0SEirysIQXkZnPCscpMb3BUlIsGW2wjIAk8vleMr48XuOGDly0+Bp09IAMG/ePPmhDx1f+dRTz9f1dWbKggAee+xpDS8MQwFoaMCSMdb3fe37fu4DH/jAzpUrV3Z+7GMfGwgvkHbv3l35/PPPDtu0dkc1PHjGkCclC2YWKtpfshQshAxSyuv5VNOnNi28e2H6Y1d8LDjYLGvevHmyqamp/M47fz0y6M1WBGGg'
'~$b64_logo_beyaz += 'iEhqDUGCSDHEkCHDqbG+EUFg7ZY1m7uPm3j8pjcXL9ozq2VW8JaZ3vTbvbBL1Xi9SQbSyFCS/XTAGQo57PIoAytSFVlSSHImHXBZddr2diXZh6dbcVka/yDxcVxbS85COFLk8QkAPARcBrK5aMbTBxYJsJAQ+hF8p2cAII23VBkfwr3lPrb6IXyqLnosoAchaiwQF9LVKEOGQuQIqISHgOPflMEnjRxpeCTh6QC9QQ1GZfd+LPf4TXagzuB733cP1lWEqDAe0jIBFh5Y6OixU/BJwecepKGQYIUE9yHgFITtRY4VUlyJDHXBk2XwyUO3yCDBKXgEuI9GiCobQlqFHANAJwCgU6cxLLcIc8L9vJ72ncx0B9Qvj0vY2Zh3dL2s+2Mn7Tzndn3uS/2T'
'~$b64_logo_beyaz += 'XJMEWs2R8syzmYLfGwoMw5BlS4ZM5BulXbpj7ZIaGTAZNzxlBgv3vZACu9K7cOqJJ+OXd9+GCZMmIAiCvMK6Ugrbt+/A3NvuwF1334WNm9ZDwENZqgxCErTRsEX9PSEErLUor0jh+eefx8SJE/IJ7va5d+DiORehorwaxhgIISGkgBSOeNzbl4bWOYwaORrnX3A+Lrl4DoYNH44gl4sSIlBWVoGdO3dizkWX4D8eeQipZHkeIUTRVxsZtUoBpAPGdUfm8J1pFtmAoSS7IRsXo7oAiEiGzeFujefB79Pyh+W/Mj/YjyUOQIQ3fvcD/4nWJ+S2zkqRqQmoPFdNZSMSXJatpPefdXL+T8OgioNsln/5xz+Gra2twX/zuiPnzZvnDwIkBg1CV1cXNTQ0'
'~$b64_logo_beyaz += 'oLu7u99nNAgCBoAbbrgh89WvfpV93y8DAN/voXQ6QQBQUVHBqAPQUbhPdXU173p2VxAt7P2qrsceeyyxe/dulUwmyff9t1wTQXXA1UE1V3Z12ZNnzcodaoV74403JiZPnqwymYzwfZ/S6TQBQG1tLdLpNIVhyBUVFay11meddVb2EI9PzzzzTAKA6urqop4ed/71ANoBrHlpNTZv3MIAcNiQ8aZl7pzMexgE8j8hqAnzRIQmfVe1OJvQJNswhRqxnCOpxX/o97UJ82QbltFMwEadgHf8fOhQHrwVs8w35WM/TKLmis30xhn36ItemAeWsyI2+QzMUPMxX09XZ19lRe6nAWdDy1pYWDII4dxyDSxpWHbVHISFZRNVdDZKhBZSCXT1dGJQYz3+7Sc/'
'~$b64_logo_beyaz += 'xHkXfCFarEIwMxIJHwCwbdtWPPTww3jg/t/i1cVLkMm63YKUHhJeAsrzQACMsUiVJbDw+YWYMGE8+np7UVZejltvux2XXnIxUsly19a0FoHWAFtUVVVjytTD8dlZTWhqasLw4cPjBRPsBiYQQuDxx5/AlVd8HStXrXAqJaHOJ1aiwsssCEhnGd+dEuDao0JkAkCpiGK0N4yWAJZ54r/xJfsZLV7ayYfNGD16Y4CWmP7597sw/xsvECotuu+VeDuE/gGoXL/HktChn+7bpcowvTuXC96N15z+69/Gd+25HFqCA5iaAdqOOckhYvYiKfyhW5MvnDU3ffGC4kquCU2yFa1muvfJawx0c8hZbR0OUdriBAcTJbY4qRlYigG1rqqTUiAbZNAXpvHZz34G'
'~$b64_logo_beyaz += '/7fle5g4aRIAIJvNQGuNVDIFqRTCMMTixYvx2GOP4ck//xnr1q9H++4OMAPVVTUgEJQn8NzCBZgwYUIhwd16Oy699GIkEikEQQ6NjY044ohpOPWUU/Hhj5yBY4+ZDs/3oLWB1iGEEFBKQQiBjRs34rrrfoS77rwbRIRUKoUgDB0VICLsFpMwe3OM704Nce0RIXLaNf1JRvADFMSaHfwtgliAWAkmC+rpFWUz6u7sfW3v1uTf4f3l99bic0jnfCgLCL/Dx+V3+Xnxf+HrVopS/M8vpw/lj2OxzqvkH2c28MS/aJXt3OEt/8wtvZ9/dl9J7nh1ztdCyv5MIxCGQw2wtGQiAwUNQzriShhY1lG70lVyzkLetSuFIHSnu9A4aBBmX/JFfPni/4MhQ4cC'
'~$b64_logo_beyaz += 'AHK5LJgBJSWU5wEA+tLd2L5jJ9atW49169fj32/4ObZv34GyshQWPDcf48ePQzabRTKZxNy5d2DOnIugpMIPfvADXPjFL2Lo0CHwomNprREGrnuXKitzXePOTtxxxx248cabsXXrFtRW1QBECMMwElZFXoJLRSopmdDip0cGuGoaI5szBb87YpAoaEw6BTlmS7GqBYwnhZ/W8tyaX4cP7Lc1WYpSlKIUpegXh0T0bgHZeWB5vTnz2R655Udlurp+UDjpD19PPvy5FpyumyOyW2tEH3hZP/hzj/wmhbJuj8o9CV8r9qGsBwkfin1HE2AFQQoElSeDEySkUCAmWGtRU1WL3nQvrvmXf8UpJ52Of/2Xa7F27VokEkkkk0mACL3pHqS7OyGVh3FjxuJD'
'~$b64_logo_beyaz += 'Z5yBOXPmoKamBn29mf6cxdjnSQgI8iGEhyOOOAIjRx6GvkwW6Z40+vr6YK1FqqwMqbIy7NixA7+45VbMOO10fPvb30HH7g7U1tQ5aoEx+eQWH98XhCxLWMu4+4QAVx3ByAbGcd0IeZsLJoAkOd6Ls6CLVUt00oOfNnR9KbmVohSlKMW7mOAAYBZgm8Fi67AFP+yWm59KhjW11Xbc/d9MPvldxzAndlptrWYGZqiXg4ceKueyT3ic3OyhzJfwtYTHkp3aiWQVceUcL45YRpJeArCUJzyHoQN01FbWYvvWnfhB8zWY8f4PYvaXL8Jj//kndHd1o7yiEhVVNUgkU9DWore3F+l0D3K5LEKTQxDk3HGKS1giKOlDKQ99fb0uoSV8VFRWoKysDFpr/HXh'
'~$b64_logo_beyaz += 'QlxxxZU45eQZuPyyK7DyzVWorqqDlAJBLnQ2OrE+m8tuUMToDIBBMsQjp2Zw4QSNbE5DCle5USTvJ4TjqvfzzXOS3DrhIdFnxJ/WJM0/czPE3k7dpShFKUpRiv2HOvS7EAPNdM/Glux3qifP9norFvhB9fBaOe7a76jnpyzSd1/eilldUcvSzMAMNV//5q/vSzTNkMa/Q5H3TzmkDTMbyZBMDGujVh0KZpJ5u/h8RWTcbEpbJP0kylNl6N7Tgzt/dRfuufteTJo0CTNPn4HTT5+JY6YfgxHDh6O8vDw6ZQCwMFZD61gfrZDgYmWVispKCCHQtqsNr7+xDM8tmI+n/vI0lixdgiAIUJaoRHV1NbTWCIKcu+9eY9nYkas7C5w+OMSdx+UwptKiLwN4'
'~$b64_logo_beyaz += 'Mn5oLiiOU+x75L46rTropEAiMGJFt0598bi7e0NudjKUpY9sKUpRilIMMFu93TvGZO/vJp44o1IPfZRNyigqS2bErqXbadklc/W5fwNi6OctNB/zdROa/c3eyqtDZP9ZI1ChzYYgJoYRTBqaQhjSMKzdnC6SU7bQYNKwEQCFYZ30KQAhXFLI5bIIdAApJAY11mPs2DGYNHkSJh0+Cbf+4jZs2LAelVVVeH7hXzFl6pR+PLg5sy9DVU0lTjv1ZBhrsXTpa9iydTOsdWjIhJeE5/vIa9ZFinKCIuNH4cwrFAFpzQhDiysnhbjuiAAJMHoZ8IrmbI7mGKmVSucfHXkgwjKZhGA/gNzYYeRHh/06WHEIoJJSlKIUpSjFO01wLsk5isB3E49eWhOOu0Vb'
'~$b64_logo_beyaz += 'r08Iv0yLrmw3bfvxgsp7r3+p4/5uALgIF3lzMVcD4FMT530gy33XWejjNQcwHAYWoTAUkiVDIUKnegLHjbNswAhhEERJLlLQFs5ElanAj2O2yOayyGazCOHAIRWpShhrkUx5eP75hZh8+CRkenuRKi/HbbfPxSUXX4z6usHo7UmDLcNL+BDC6X0aY2CsdW1TEVdsERk84rlJ4RwhurLAsLIQP5kW4AujNcLQmaMKUWymiH6GUSS54KQB6ISkRMhYlWXvk1X3BG/Oa4KcVZq7laIUpSjFIYd8J3duRQvPA8srzKSXjvPO6klx1SdgkSX2RTkaPjBcjz9rqnq/GV5Dqx7IPJBhML2IjsTT5pdrjjQfvNeo7CYGRiryhjNIgCgkFnljW0GEvB8e9/eJ'
'~$b64_logo_beyaz += 'LPbvdOhDC2ONA3vAQnoSqUQKZckKCOGepu97mD37S6hvqIfRIZTn44UXX8SfHvtP+MqH5yl4vgcREbPZxPrdheSWbxIK19j0BNAbEjKacO7kAPdPz+LUOoNsGJ2/E51ylmoomB7mnaYi7XVm6KSgRAB6M2P9j1ffG6zmJshppeRWilKUohRvK96x8+4skJkHltcFH/5Z1tt5CamMTwiFtkFvhR42dag99rZRPef9dU7Zzy8gkHgcN+UAUCVO1c/nWu8YGgw5OUHqawn46xMoS3jkexK+VewZxYpl7EzA0iEuSRZag5ETNgkZ2TnFdhKu5aetQWhCMJtogFVs1VBsIwsYa5ALAgRhAG0MW5eTAFDeebtYKE6Ra1V29jEm1hs8+OkQ970vixFk0RcA'
'~$b64_logo_beyaz += 'Im8XQWwtnGwbgYt5jUSRGwZTmCQkAovlfdr7WM29ubUlxGQpSlGKUryzUH+Pg8RJblaObmtO/rkjwUPvFOxVWAQZT5eLBjr8yG4k77ms7K4vE4W37KlY8J/37ZzVCwCPYm4fcrjpY2UXtnbo9s8TxOeJ5XRLQoSuTRlEtuWCWZBgSSwYxBxxzZwvEgtE2rwMQECQcxFwGpXatRklQxuXMziS8nLmpLE4s9PO5ci92BmLCrC1ecK2JCC0jJ5eYFC5wdUzDL76PovqLou+7Rak3CwuKjSZuSBVCmZQ7LBUEFEOE5KTOUOvpMGfbrg/t6WU3EpRilKU4j2S4PoluSzN+7/JBTtTYe3vfJscHFI2KyDDSj0cZOg0LdOn1XX90+sXpY57SPu7H+7p+tfX'
'~$b64_logo_beyaz += 'WgHzWN89OwDccCEuvPVN2XZqKIMLiOjjglFrWEJT6KyRmK3lyA0usm933GgCBPIme5ZtlMQY1hpoEyDUhCDIFdVtscoIiuzTKUI0Fry0hSB4UiA0jJ4sUOEBXznW4NsnaYyvN9AbgWyXhfKjTqrzfiq8OAXntdiK3bn/WULC52Q2pIVtJjlr1G8z20rJrRSlKEUp3mMJLk5yzXhGtWRPm3+19x//lOTB93hcPT3LKucLK2toUNClDULQEUmVPCKb9b9dnfjRoi+i79lQ7XmGKja/fs/Oe9pg8CQMnjxp8EmN2TSdHhjxEWZxkmUxhkn6ztsyqqoE2Zg0HcEc8zQDQRLMxrmIR+NGa7hfBVcYqckoQQJsLVly3iBSEAIW6M0Syj2Lz08JcNVxFtPH'
'~$b64_logo_beyaz += 'MtBnkV3DkBmGVAATsYg8RTkyaslDUsi5sUY+b0YSfE8A6YBu3ZLm7xz+SKYnQkuWklspSlGKUvwd4l1x340pBJfXnVs1Tp0+txLDPruj7QhtkbFCbRfdaLM9toctIK0wSqMPObSzRt96LXuWhehbSZ5eI1VuRVlVz+aqiq2ZTb26pj2Nyb3aHpcz+mgr7HjNYpi2IhUyk2FNDAMTGSUXW6jHszfLBuMmjEcqlQCDkUwksLNtFzZt2OwMS210X2Ng2CJrnEfv4ErGJ8cDc44Kcexwl39yXQzaxRAh8hb0kRF4zAVAbHWTPwMLZsAkJSVyjLY+Qd+qu8/eCwAlKkApSlGKUvwDJDigoFtJElj4uX/6Vt/241pWv/bh1MbdY3OEHTL01iNneznLAYeU'
'~$b64_logo_beyaz += 'Ro7TwiBQhnLQCMHSIEtpaMpmDWX7sujt0TboZGH6IKyC0LWazaA+o1MZDqShkDQCGA4L4uYR7DGWxLImRG827VwMovBVEpXl5SACjGX0hYxcRgMIcXSjwbmHA2cfbjG2lp12VtbCdgHUWTBDjT1uWHLxt+7hYxgPw7AFJTx4WU0Le6z3pcbfBau4CRKtsCUSdylKUYpS/IMkOLemx/AK4pe+XXtyqnPULT3bjj76pcUfCrdsG8q96BA57IGV7aSpGyFnEVJgWVgYMggQiBChCDlHOZtBgFzeNtWygUaOrQisppA0BdAUwCU5DRF7OotoDsduLgdywBOwM0e15MHAgyGFcgWMr8zhlCFZfGRUiFOHAeUpAzAhAEABAe0M7mOQRGGkBnJSXRJM/dxJ'
'~$b64_logo_beyaz += '83AS4wskQks2Z3Frbwd/Z+iT6OUZUDQfuvQxLEUpSlGKf7AEF8czM2ao0+cv0J+svqDmurP/89/rU+GF7dsm4PllJ+Re2zZSbO+F6EEvETIoI4byAliRQ4gQOeQ4hyxCaIQccMga0X/ExGQ4gCaNAFloysFQAMvaiRULgMi1KS0sQmuR0xqZMHAJDhZVCYWjh/g4dbTAh0eGOG5YDqkKAYQGNsMIDUNYgLsE0M3OaV4w5dX/CSAZZzIuvKoMZsCCyEtIUNZgcY7Ed2oeMH8BSi3JUpSiFKX4H5HgAGBeU5Oc1dpqgCQePPrUzxw3adH3R9Z3HN2dTmF12/Bgxa6RYlN3o2jvHIn2zmp0hAGnsQcheshQBiADSwFAGlZoaASwZKE5gKYQOe5DiFgD'
'~$b64_logo_beyaz += 'xToOHCwMMywbEDHKlEVNMsRhFQGmNhgcP5jxvkEGkxsYXpIAFrDCwrikBaEA7gLMDgayYFcNRkLJUe3GEXKTBMWzNgbDCobvKSBrxJ6QccOiHfaG0+cjzc0Q74JZaSlKUYpSlOK/K8EB+YYdEcECXPHkae+7aNqIlXOG1HdPRBKAQNhrKtHeUS/W7arEmp1JbOtU2NEn0JXzKDAS6ZxCnwF6bRYZEyBADiG51KY8jYRvkFA51PgBqlIW9SmNYSmNaQ2MCfUGo+oJtQlGImEAa4A+IMi5bCM9QCQJjuwGcCfAXZbZACwJbBz6n6IECBG5HbhnZiFgJZCQAsiFtAeEB3aFfONhf8BqAChRAEpRilKU4n9ogitUc5Czfg8DBi7FzRWXnP2T84fWd361'
'~$b64_logo_beyaz += 'vjI7FSIHhNCA8zvVGqQtAEnQUiETKvRmBPWFQDZ0aiUWLuFUJoCqpEW5Z1AuDZTLQYVQ7qaFdPdhCzYMkYvEjyVABkAPAWkGM4E9MNtomqgpD5Jkyc7qBmwtAwLwlQICS+sN0V1ZsvfWPYCNcWIrAUlKUYpSlOJ/QYKLH5ubIOKK5iI0l33/gl9+pirZ/RUfuVPKpEGfZmaLwBMM5UMKJQjEgGFy06uimZdA9D+XRqyx0IahLVzJJQDpM6QPkBKQBFhrYTkax/W6ig0ZAlkGuWTIrkrjPJgkkka2BLYAeZ5iAQAZTWuY6JZ2tveObEVHPrFNAZdmbaUoRSlK8b8rwSFKUYSiRAewWP7ZYR+sK+s+rzwRfKQiZQaBAGOICRxaw2DLZA0JMIgEgyTF'
'~$b64_logo_beyaz += 'OQw2srQBIgCIQF4ViwRAkiAUwSqXczgNmHaAuwEYgFTem44RmZKyADPBkuO2SY8cazzLnGaml7JMf0jD/qZfYpsHS1Sq2EpRilKU4n9tgts70YlWmNg/Zum5w0aMKO/6WCqhPymVOdmXtgawQMgIDRlYtsJVbwQiIsuFUik/J+v3RF2P0YJtAEI3mHpcBWedpY2jzDkEJAQBJEgoySr2XcgxBQy8EjL9MbT2j/UPYln+OZRakaUoRSlKUUpwBzqneU0QTf1ae4SN/6dqbJWfPV1I8yEJe4JiHp3w4Qx/GIAFjGHLAobJmQWQBKQiWAHAMGwWsN0AugAEEVhEAUQg63RIhAKIBPJqJIHlEAKbrKDFGrQwK+3CZwxejT3a4sRcSmylKEUpSlFKcAOv'
'~$b64_logo_beyaz += '6hiEWRDYK9k99/Gq2lH1vUdUp3CML8x08mkcWYwTHmqUtIl+JkABgF4AaQAZlwiBKDHGz14AoXO/6WXGTkvYAEOrGPy6lnh1t8Cb41rR1e/cSvO1UpSiFKUoJbi/S7JrhsBy0P6Syvbz0EiV3pCUDIdLiMFWI2XTtkr2oIYCVAkFP5qlBQxkQOgjRpokeqTEjhxjJwu05Sx2Dm5F+iCPzyhVa6UoRSlKUYq/e7JzCEzJzVDcBEnv1vFnQM1rguR/oI1AKUpRilKUwsX/B0i1hi6a2tTZAAAAAElFTkSuQmCC'
'~$b64_logo_mor = ''
'~$b64_logo_mor += 'iVBORw0KGgoAAAANSUhEUgAAAbgAAABzCAYAAADqkhdwAAC7D0lEQVR42uy9d7wdV3X2/117z8xpt6pLlptsy72Ae7chVGMgBAlIAgkk1AAJSQj5heSVlE5JAqGXhAQIMRK9d8vYxjYuuMlFclWxuq5uO2Vm9l6/P/bMuUeybF1RAnnfu/0Z65ZzT5nZs5+91nrW8wj/64fKMtaYk5gr97BT1/ASB/rzeWZU1oBZx1q5h526mmVeEGVmzIyZMTNmxq/8iP5XQloBPGtYwxrErQHX+/s3cePAQHX2YMXJPCfmMFE/26gdskQ11CcejRQvxluv1rdAxp3Px5y4XWryxyaz0R2T7BoRpEnPc8s+oIeuAmUG8GbGzJgZM2MG4H4+0RQqiC+B5zV8pT4/'
'~$b64_logo_mor += 'Ov7UyJsLrTFnoOZIkWixcWYYZbBOxaAGUQOAR1E8CogIRgXB4MXjSMk1yytRY2w283f/tTy4Gdjg1d3TsZN3jpmd90tLHusFvdWoDUC7zM+A3cyYGTNjZvzqDPlVf4MrUHMyyHKkCyp/wf2HVY29OJHkWSDnKXJsrLUoAKHHi0PxgHpRvIKqeFQDvGk3hSkYEQRBMYCKV2+NWDEqGEkwxIhAKpM4zbZ7ye906n+QMfmDDfkP7lrDn7R6wS5EduJnptbMmBkzY2bMANwBxzJW25NY1gWLt/CjWbPMYc8AeTHoJRVq8ywJOSmO1BnUaYAqUdQIAggavg8fVsN3IKCgEn6GCFr8pSiqKCheRRBQIwaDGFETWRI8QoeJzOPuc5JerVH7Gw8P3Xndp7e/'
'~$b64_logo_mor += 'YrIEZYAZoJsZM2NmzIwZgCuGymowy6Gb7vsL7nlqTeq/bY399YjKUYIl0xZAWgCXGMSYAFdFdNaFtOJppz6sR8taWs9jQxQXHliekgBzBhVE1IcYL6RH1aiAhSiyUiFlklw69+S0v9mUbZ/9p/wZNxfPIMtZY9aw3M1MtZkxM2bGzPh/FOCWsdr2AsHf2PXPRO0bQJ5ZZaCmkqL41OMBMQqiqgiICenFEJIVvA8N2IcIqErxQQXKKE48XqcCLBFBVIpTIogoxfMHKAyRn05Fg4KRyBuJvCpGiGKDoW1G04zmV1Mm3/cP+TnXlKd5GZ+1M0A3M2bGzJgZ/w8B3ArUlGzEZaxOTjVPfVFE/Brg8pCC7OSAEzAGI36f9yz0ZBnD90oRp/U8ovsnguAL'
'~$b64_logo_mor += 'sGLfepwqBlNiYBHtlYHkVKynqiiiFiNGIgRbQKnxilMUa6nY1Ix7J+n3Wmb3h/4hvfCrgAupy5WsYtVM6nJmzIyZMTP+7wW4Mh0ZyCMrzX0viaj8SSzVsw2GXFu5R72CDcAldLOIRSpRUDFiUJUiQRkATrqQJN0qXFl3Q7SM9/B4HHn5doioYCXCEhORFKDmQyQnFMQVwRBRvkpIiuY4cjwpTjMcznm8SaRhHY6OHfvRiGx6x3vT53wFAhmllzQzM2bGzJgZM+P/EoBbhto1xQL/19x/ukr0j4lUnw2Clyy14X0ZjwbwKiMxLUCmSCdKyCwCUqQTJfyu+/gi7ippJupQBSOGSCIsCUYtKpCRkskEqW/TZJIJ2UkubZrsoa0TeHFI94wZqlQZ0CES'
'~$b64_logo_mor += 'GSCRGglVKlqnqv1EGiMakeHzjFws1diZDk3Zs2a7Wf+XH09ftn4FalaGmt5Ma8HMmBkzY2b8bwc4RWUlyCrEr+AnQyJ9/58QvSGRWp/TTqqiYsBMwVRJChEUUxbWAO2S++nW2GSfRCQheYlXjyfHiiHRAEQihkkdZSePsk3uYzN3slM3sIcHacoIbWmhNsUaE+I0rwgWQxzqfOoRICImooYlwmpMjSGGOYJZsoTF/gwWcLwO6jysVLxTj1CNJ+3O3eN209vf3XnaRwLYr56pzc2MmTEzZsb/ZoDrXchXmPuWG41XxFI/yWmaI+q8+kgAU1TTjBTgor0lt8BrlDI46yYRwXYhThDxRRUuIqZG5BNymWC73MtGuZUH5cds4S5Goy1kMoHD4z2IA4PB'
'~$b64_logo_mor += 'iA2pShOTkIQmcRW1miDYbppUxGCJRbyghAhPxCJUiKSqVR1kSBczn2M5TE9krhyX9+n8WMHsNRs/92D8/T+8qvW2x4qUpefnpTE2M2bGzJgZM+N/BuDKmtOfc+1wnyz+F5Hod5x6QNtGsKqBd2+KtGM3CpOS5i9FpBYitjIFWSb3lPJ3AdYSqlRokJLxKLdzn/0G61nLVu4i9R0wEFlD1daxxIDg1eM0xznXxRkRUSNGLRbUYDTCEgtq1EiAN+tjsWIVjFqsGhK1xFgiUZzkpJJLB6sVhlnMUXqWP0Yv8As4tZLJ2EM77fo3/lN6xTc1UECZSVnOjJkxM2bG/wKAC/Jaa8xylrtV3H9xZCofiLRyairtjldvDKYIxwIt36iIlFwQTIjSZOqNKlPp'
'~$b64_logo_mor += 'QSumC3xOHR5Hon1UpMIe2cRdfI/b+SJbo1vpxONYDDavgBe06CgwJiiZlKipqqj6otYXYkGDiBGLaDisWBUiZ7DeqBVLHInaolUhRJFGLUYiUMFgMovxghFFDEakrgPM1WPzE7i0Mpdjfcc3//lv9dy3A+kKVpgZluXMmBkzY2b8CgNcoP8HJY9VZsMbI5J3WrW1jLQDRDDVc2YkNLapCEaZatKWgmCi0hNVhS+NSJDlUqUiA6ARm/RWbjOf4Q75OnvNZoyBmh3AEhcUfwfiyV3eJa6ImKk+g7KNDlGPmljjHbHWvhZJ5SdG4y2Rsbutq4yJ+BaAKImoGcjUzxI1/YrrE2PnoHaJgaWG6BgRc5jBIAgxNWKtZJZYHbnJTMsP+IVyqj4nnmVmfeUp'
'~$b64_logo_mor += 'w0/5reU750/MgNzMmBkzY2b8igJcCW5v5br+Abvw3bHWXuM1yxH1HrVdVmSIdzAaMnPSI6GFdimS3RRkKY4MihdPjX4MCQ/5n/BD+SB32y+S2hYxMZEm3U8oxmCMICJMTDRRsn1OQbVSRQpCSVfGC8VgWqLRZqNmjxhGLGaLED2EY2OklQepmIe3Tz604wnOgjm9du3CNPUnePHnIZxlNT7Tanx4JEn4HCppx0yQatsfyVnVRfEx3zlqznEvW7X52XtmQG5mzIyZMTN+xQCurLe9jVuO6DfDV1XpP7+jzQ6iNiQiw/AKBsEWoVPQhSxArdSHLFOUBdFEDHjNSXydmtR5WG7h+7yPu+3XyWyLqtQwPsZpXvSvFQolJvx9HMWcdfbZNBpVcpdjrOWh'
'~$b64_logo_mor += 'Bx7igQ0biOOE0FMHKlowNkVEMCFd6gMYi0WK1gWD2W003mDU3KxEP6yY6Mdb2w9vfCKuyBk8e25m/bki5jdEeZ4lmoMaFLJc0rTOUMPCda4ytuzm5je2wQrDDMjNjJkxM2bGLx/gSnB7Ow8dWTPmazHJKY60papJGY2FiKyoVdGN2+iGaiKFKHLZCKCIStGHZqgxyFbdwDXyfm61nyWzk9SkgSHC40Iq0gdMUJ2K/DKX0t/Xz2233MKSY4+RdrtFtVrT973v/bz5zW+irz6A974nXiyjTNwUbVMKJogIiBEkCoBnCi0W2Spib7KafKNO5fsbOxseKj6ZgTMt3NoNHU/jGUdrZF9ovLzESHRuTBWneSpIgvibpM4VN49/aXf4W2ZAbmbMjJkxMw5x'
'~$b64_logo_mor += 'mJ83uP11/OCpNWO/ZYhPyaTd9uIT7fajTemLGERUewWOyxqYTjVpq2JU8JJTpY9EEq7mQ3zAPIcbk3/HRlCXQVQh9xneuwLcyucrtSg96j3OOSZbTbz3eFeCoC+iw1KouUA37Uo2W1E1IliQSCFSsEX7eO7UpU5dx+NTb9xCL/kLnel8dILJm+ZWjlg9Pzn2ypM4KSrB7SROSi7l0uhOvvvwXfm3/iXyOy4W/LM96Rojkod6nT03b/lPnbnwefUVrPiFRNozY2bMjJnxf/v4uRieruDqaDmS/1W07lzjoi9Z7IKctKMQowWKCt2obaphuwjcClALhMYpVRIt2rz7mcsWbuML/H/cb6+lZqs0GAygKXn3ucveONUuzR+MQb3HiCl66wTv/YGTiEFK'
'~$b64_logo_mor += 'WUT2o+qLiKoncGYKUFYRDfGnRX3o/1ZyQb2qx4ifreqWGeOW7aikNy2QY9ZE0nfVPa07tgBcyqURwDVck+H4NvDtM+IrTo999ErF/HaV2nPaO5vvWcWq1yxjmV3Dmplm8JkxM2bGzPifjOCWoXYVl+d/wd3nJL7xFUEWOLJOsJMpxIyVQLcP1jZFZ8CU6PFUK8CUFklOjqFCRMJ39V/5V7mSDdG1NEw/ohGOHBXfo2ASUpGB2F/Q/gsYM2KwNsZGFmstRkS1QEHve7J/sv+X5TMH4AvmAiq6zzsvrQoUVRVFrYpaxTsVTT155iU/10n27tSP3rCouvT/HFE/YeE1XJNfwzU5LLPLWGZhhbk9+/odN7sv/1Fu0qfntL9XofLqpyTPe8sa1rgVrDAz'
'~$b64_logo_mor += '03VmzIyZMTP+hwBuBWrWIO4vuevERGpfADPP4zqqanN1gX2vxfKvIcLySOHIZkJFS0ODt+32kAmenH6GcEzyH/Jqvhz9OT5uU2MA3+MGgJa9axRJz6mmucAOMV02ZlSAWxRZjLXIEyT9ilSlqBACORHRAsTKml54Ti0iOo8XL56yVTvAoceLirOgRtDUk7VVssWOdFXq8hsXVY//08WcV4M1bg1rgFXACrOMZfb27Ot33Jx/+Vk5zT8w6l771PqvPWsVq/wMyM2MmTEzZsb/AMCVrQB/x/q5FdO3JpbkME/eceoih5NADlHp+qmp4hG8Kl7L6Ei6/5lCw8OR0aez2Kg38z55LndHX6Fu+kEtHlc0ZPviOX23hlboZBVRXAFuXTGU8JqqiushoPTG'
'~$b64_logo_mor += 'aqoeY0z3KGPCMrIML9M11ymoKD1GOhL8CbRU3JKQYA2HM6o+8vjcadZRyQ5Xyd/lqrtuOCw57rmAAzyskpCKXGEAf0v+jQ9akz8H0TmwzK5i1YzKycyYGTNjZkxz/JQ1uBCrrODqyJn4ExXqJ2dMtlGNi/AGo1Pw1W0DKP9ag0uAKSSVTXBpQ/HUdTbX8gm+FP85zraoax8OFyxupAdZujBTEEXEYkWwUYSqkqYp7U4TAGsjjLHkzgUDHujW6bqQJcLk5GRoyI5jKkmCteFvvHNItzY4pSDW84G6qipeFdt1L/AF/THkTA1gBOvV5aDOiD3dW/PVhdXjPhyJ+btNrfsfA2zZGrCMZXZNZ83DdHh4ZqrOjJkxM2bGLzyCCz5uqxBv5fAPJlSvaOtE'
'~$b64_logo_mor += 'x+HibgOAhn6x/cl/0iuA1a1ymUIuWakzwDflnayJ34yxjgr9ePE9NnAFvbEklIggxmKjCNQzOTnJ6NgIzckmff11OeOMM/jt3/5tmTdvruR5RmQsNrIB9IoorfxXvef5z7+S517xXI444nAyl7N3bISJyTFyl2GMwdoyDVo07dGTtqTHAbz8mZSuc+Hzebw4nHhxxuMjpy716pzi3pD67KaF1eN/s4jmAExBLBF+jmzXmTEzZsbMmIngnmCUJqWrzIa/SKTv1ak2OyouKmWShaLuVURm2hP5lDQSw1QYFMDNEKnlKvNWrks+Sl36Ua94ySmfVwuJkxJMjAlg02w1ASWOEjn9jNO49NLLuOzSSzjp5JNYtGiR9PX1ccYZZ7B161axNtThADXhX6Io'
'~$b64_logo_mor += 'whCTZo7XvOb3ueKK57Fjxw7uX7+ea6+9ju985zvcesstTEyMA0Jf3wBGJESDRSsDPU5xIfuqRX0QFRRRgxOPKZrWXUizimBNME/1HSNmMbj/Wlxdes4x7YV/Gggo3R64mdTkzJgZM2Nm/CIBblnR6/ZX3PssS2VVrp0UVVPS9ANxxBSpxx6fm0LvsevTRqAkKooQE0uFz8ibuDn5NA0Z6DoDlK0Dqkw1fRfft9oh/bh06fE874oreN6VV3L22WfR19fXfdlOp8P4+HgXHZx3ZWqy2wrQZVyqZ2RkBOccs4ZncfFFF3HxRRfxZ2/9U+65516+8c1v8NmrruL22+/AGEt/fz/e+cJ9YCrl2W1TmBJCQbsdf6XduEfF4AsijhEbqWqmOFUT/eGD1R1H'
'~$b64_logo_mor += 'H1s/5+UP7PnxGDON3jNjZsyMmfGLBbigjSju7Ww4PBL7MVSNF+dV1IgGNocp5JELDClSkvtS7oPMlXQBrEqVz8ibuTn6NH0yiFNHoKNM6YkARcQGE5PjAFx00UW8/vWv57nPfS5DQ0MAmnY6jI9PiAhUKpXuUa/VA8A5R57l5ddSApOqwzlHo97AWqu5z+m022RZhhHhpJNO4LTTTuVNb3oT3/72t/jgBz/M2qvX4r3SqDe6RBft6e+bqtMVKtLhAUWpTrRbA5QihSlRIQmWt43Ez89aza8f3TjlxQ9P3r0dsEylLmfGz3koCCsOoZl+ZUhMzJy5mTEz/u8AODmZk2UZq20k+pGY6uG5tDqoRtLDXCzXcimDt+Jr7Vn1S/IFaqhJP5+Vt3Bj9Eka'
'~$b64_logo_mor += 'ZqBgSWqZ4evS/uMkIU07tNtNzjnnXP7srX/K8668kkqlAkCz2STPc6Ioor+/r/uzhx5+mPX3r2fvyChxFMSX89x1o7kAdKF5u1qpcPXVa1m4aBFHHXUUCxYsoFKtkrY7NCebRHFErVLlRb/+Iq684nl8/Rvf4J3vfDc33HA9SVQlqVRxPu/WCbWMPguwCxJiAa69+nC2pPAqF4MjDy0TmNir64jIRerNN4+rnX7lhtYdW2CZZabZ++cPbiswsgrPqkMArFUz521mzIz/DWNau9ZShuuvzH1/VGfwX1KaXXArXNCkZBmGylvZfzal7Fj+Rgpz0X7m8RX5K74Xv5u69AXNEjO1pS4gAmstE5OTHHnkEbztbW/lla96FdVKhVazSe4cSZxQqQagGx3d'
'~$b64_logo_mor += 'yw9+cDXf+973uemmm3jwwQeZGJuU/kYDRbGx5Yc/vJaTTjiesYlxBgYHec973sNb//hPdd7cuYzs3QsiLFy4gNOecgbPfMYzePrTLmfpsceBtWRpitdQ/4vjmE6nw8c//m/87d/8Hdu2P0at1tfbf9AF6PJ8TEWxxf9FsFgQgy2IOZYYoxFGTR4RVxC5O070hQ+MrXuQ/93pyoPNtf/xiKiQKdU7f3Nw+Oi+5mJIEFGTdTJbPiYjRjXzkU3yOJJcJXXe1fLhj4/OMFv/n4v0VVYeQqS/shvtz5gY/8oCXNnv9pesO7ki9R8h2gCnqiK2FHvsqZWFJ7XdFQQJvW9lw7Xi6GM2a3k/X4r/gpo0uk7dWqiRoGCtIXc5nU6bly5/Ge/6p3eyePFinHNk'
'~$b64_logo_mor += 'WY6qp1arAbDu7rv4/Be+yOc//znuvPOu7nuvJlUqSQVrDOqVSi1h7Q9/yPEnHM/k+DiN/n7+5Z//mT/7k7cyd84c0iwjd45mq0nmQipz3ty5XPHc5/Ka172O8847D4C0BDoRkiThoYcf4s1vejNf//rXqVUbGGtRX3yWct1W6RqpUrRIhLSuUdHQeydqRDBqxGK8JfZxHpmkYow8WDPRlesmfnIv/1fW5Kai3f1l3H7RkduuV/adNBA1PyeqS1BxKNar2p4lqST55CAdjNQ7VP+p/9+bf6krNER/MwNdob9yTN+VwMqVZYFgBmRmAO7AuxYjoCvlwS9Xpe/KlPHMqNiu/mPgStKjvl/ELKaLcSUD0omjocPcxpf47+RVVG0N9YXmZCHGXEZt7Xab'
'~$b64_logo_mor += 'arXC3/3d3/GWt/xRF1gAkiSkG9des5YPfuADfPtb32FsfIxKlJBUwu+CMfe+7M1Go841113L0uOX0mo2qdXrvOud7+Rtb3sbc4aGybIMr+GvTBF95XlOp9NhsH+A5155BX/w5jdy7rnn4b1ncmISEajX6yjK3/3t3/M3f/O3VKo14igmz3PU+1LqK4BeV2pautqYRkIcrFo0vGMwGKwmGmmcx5JUrJh74yi9+L7x+/YU1+1/xcKqqmbt2rXmkbVrozvHxmRgclJYuBC2bmWs0VA2byZfMO63bduoww/V9Nfe9ja/bNkyFZFf2Ocra25rHzkyOc9uXluN3bkuIwNswX7t8SLUkhfko0hsqnZDa3zB+YNrNo8UN9DMwvm/YKxerXbZOlRW/fTz6vZP'
'~$b64_logo_mor += 'amPvJIsAIsVkOZJUikg/R6oGyRxiY4zrpMZKYjvaaV725sr9MgOwv5TxpDW4ZagVxP0l619sqV3ZYSITxZas+GAgo1NtYT1RnDJFEAm9bo4adbZxP1+O/kySKMH4SL0pWr28gPOYyNBqTXLUkUfxyU9+iosvuYhWsxXktuKIKIq47777+Ie//0c+97nP0Wo1adQbDA0MBZUUl/fIjHR1RvDOk7mkbBOgbBMwRV3QOwfqC086ui7flSShXqvjveczn/lvvvTlr/KSly7nrX/2VpYuXcrk5CTtTgdrDP9nxf+RU047lde85nXanGwRRxFpnu23uApT/epFjqx4lyHaLXzxAKeZiNHIqHQiaieKb3xsBbx4FcsE1gi/wourqpqPfvSj9s2//du1S654'
'~$b64_logo_mor += 'xlFLn37ZklMr9YaIF1VjwcVgxRj1iOTGS8e7zujOx3Zs+oPlyx+55ZaPdM4667XZL+TNLcPIKlz7NVtfUxF3bt6hE6wJ8WVWWUJBVEUE71XE4LASdai+Z2jN5j26DCtrZog/ALd8ROOJNqdULEkqmY2I8RoSGQDdWyAGcWFR8II3go88mjuk/J0UvsNqgy+xhmSIiQBnECkeW/7OelQt6hwSEQjbziFe8LFnvOMZ6a+y/azlknUjzUNMG65erXb5cnET47ytYvnT3NFSiCMLPi8WUkHyYpfvHEZs4k1MLcoq/yXIK8rnmJktvzIRnMoKkDFuqPTL3BsjSU6FLBdVK1JGZ1qYgIZ9rC+eMfijaSGvLIUFjgGUj8hvsDH6sdTNICpO6dL0w3xrNic4'
'~$b64_logo_mor += '9ZTT+PznPsdxxx/H+MQERoRGo0Gn0+Ff/vlfePe738PuPbuZNTyEEUizrKDrh7Rhocs11YAt4PKcRl8f3/7+9zjmmGPptNs0+vp433vfw1+9/S+Z1d+Pc65LDilTryXj3xVskdw7Wq1J5s2bx9/89d/ymte+mjzPS4cCqSQJN9xwo77o11/Mzp07iJMY51yQAJOyC9CEnrii6d1MJepAg2FOmhvq1mIlJqGiEZW8ahqVxLh33j5+89t+lUknt9xyS/zV//qv/kuf/ezjTjn11JfX+vqeHUXRIhtFUTltVL1FVURExRgPeFVNXZ7v3Ltz55fXfu1rH589MPDIs17xismfd2qSVWjztbVF1bxzixE/1/miGXO/jHKYBoKqeiPEHancP1k9/ZzZ//rj'
'~$b64_logo_mor += '8W575v/jaUlZJf7a9+vJYrhWoV7cgqJTHT0K+7TDdtecsnpR/qy7VOwTbO/z89IPudTQK8v7sr+2bLE/7agyIcJmhOvF89kL/0B+BLBihZpV04zmFBWuxl53DzdUEs7qpLievfE+b7Yn0+7rVeJmkzde/Cb5gK5WKzMA96sDcMtYbdew3P0fc/+bKvT9a0Y7NfjIqunmxhTFYrpO2KXjmyXqkipEwImj4huskT/nx+bfqZg+QTzGiFprA2kjidm9eyfnn3c+a9asZu78ed3IbWBggNtvv4M3vumNXH/ddVQrDarVCt67LmvRu2CBY6Qgs6gPzM4C4Eotydnz5lKr1kisJbaGsb0jjO4ZQUVwKL5seRBR1bAr8xokuFwRrVpjaXfaZHnKq3/vtfzz'
'~$b64_logo_mor += 'e99NX6OPLMtEVUmSRG/40Q288IUvZMfOHVSr9ZB4NFLojUnZPtAl35QAl3thTs1zZL/y48f6mF+tElFRqxarFVcx1aQSuRfdPHrjF38VQe7uu+9Ovvvdry56xjNe8KJjjj7yzdV6/cjiV96DGg/gCz1SE7ZFPR2TqFpjLVs3b/zvb3zmP1ddcupZjyx97nM7wM8lYi0jL/f79j8M7ndcTorBSjduK5r0u+glIb9gxTbjoRcPfGDPF7vMy//HR7loX/MBfV014kOpo3AR+alzx1KAlhxyG8ZUNaLkp5UpJBtZiCJot3Fi+S9R/uKC18uW6YBcCeI/fK+eJBE3C1R6Xm2fhVSnwFUl7GQ7Hs6/5A/kzvJ5ZiDnf3aYJ9qxrGaZ/1PuXhCR/JlKHpb9'
'~$b64_logo_mor += 'oodNMahKkXoMXzs8RmNqWsfgixqToOLoZ5g7zNf5sfwHwbk6U1WvqopXJYpiRkZGueyyy/jqV7/CwoULaDWbGIGBgQE+//kv8LSnXc71111Ho96HmFCPy50L4smqGCPYrralYo0QG6hYQ9UYapGhYg17t23jsYcfZMuDG9j6wAY6e0eoxZbEQGKExEIs3eYGlf1kmUs/uWqlyvDgbD72bx/jOc96Lo8++ihxHKv3TsfHxjj/vPP5/Oc+z+zZs1HvSSoVjIkw1hTecYr3Du89zju8epx6IuPYMi4cPZjxqpMmGOkYYhuJwQjijPPOZy5+/8XDFx8Oazy/QjJeqppc//3vH/5rT7/idccff9y7qvX6kXmWZ3mWO+ecqvPi1IlTLU+lKU6xeO9FvVdV'
'~$b64_logo_mor += 'TZ1z2Zz5C37j1Asvvvzqe27qL3fkPy9wa766+nIJ4NbRkhElU3vwUHUuFURxUUycE3164AN7vqjLsDPg1t0F+2IR+TUxXTMNecLjycBJe1yvDvY8T/bcOiUrVOxR8iwnb7VJFaglvAK45sYP6UmrVolfcRByzJqTi+eLuahWoU7oR33c62vv94JGEVbh1m1zWaeozIDbrxDArQEjiPab+u9XtG+xV5dZMaERudQjEdMVU85xVBmkFU9yR/xdYlNFJELEUNMBmrqDb9pVRLEpjEfDfHRFBDY6tpdzzz2bL37xi8yeM4fceeIopn9gkPe///0sX76MsbExGvW+AtCK1gMfiBtlnsMIWBGMQCQSDiiATqhGhka1Ql+tSr1WoVpLiGOLFSUWqIpQMUJi'
'~$b64_logo_mor += 'ICqcCKQUiS5NWYs7yKuS5hmzhoa5/vrrefrlT+e2W2+lWq2h3jM+PspFl1zEVVd9llqtjjVBJiyonHi8+kKmzHfdFoIKitBILKvv6+M3j09501N2s63tEKN49carc97JosnU/XPY5a74VQA2UVX59Kc/OnvJScc/85hjjv1DESO5y3Mx2CkBT+3dRIE6FMpEdmnBblEljpNkYGj2qa29zWFVNcb8bEV6XYFhDX7ktYNHxZr9g/dhoSpzZt1cWrlCBj05FaM2V7OrVRteoSCcNEMqKa+5iOjVn9Ah4Mw8R9CDRG9PAE4q0z+KXeeT/r68XX1IEZjCrCRCkMk2nUrCMZnnEz9arbWVK8t4/QkwfFk3kL9c9stJH+h1C3BVE8xMrlm+XNya1TNasr9C'
'~$b64_logo_mor += 'AKeyHPyfc+cw8KpMWj7w/GwhoKxT9jaFC0CdYR62t/AhfQFN2UmkjbAbVktCH9+y72Gispmq6SPInUhXYDlN28ydM4dPf/pTDA0NkWUZINQbDd77nn/lTW96E0lSoVqp4f2UZFepelXuu7v5CIHImOAsYITICLEEa/EEJcFTRamIYrxHvMeqEhfAlkgANyshEjQCRnwg8MuUPosPeUs6nQ4DAwM89PDDXPG8K7n9tp8wMDREUqnQbrf5tV97Ou/+p3cxOjba/buuxc/+m1oNNbkkMhDXeOctw/z95WO86rjH2NJK8XRwPrO572TOmxdfMHDui2CVD4apv6SFrpA9W7t2bSMbd8c+9fSnvrlWr1VVvTM2MsHqdl+S9lQ6sMhdEjYmUwrcIU9VqdQO'
'~$b64_logo_mor += 'r/cNzgZEf9YQ7p4gO1B3zX+KxB2mSlbUUfbZ7ndrOUbA4m0iNovq7xh+7/ZHCnLKzE4cYGW4VraZnW4MhzuHg0NQg+kBiEP9m+k855M8Lm52SKsVznG7eJ6I6OonBCAVEfFXv1/7RHlqlhdGKQd4/v2+lyxHvXDTzET5FQO41QGCNCF6cUz1aE+eK2q0sISxRBgC0BksAwzzY/MpPu5eRNvt4uT82UzqbjKaxFLlbvtNbq98loadhRi6Isnl6pa7nPe+519YsuRo0jQl1LBiPvOZz/Cnf/JWBvuHiWyC9/umCcuop2xPKHkhNgASRhSLYkSLCA7qFgZiYSAW+mNLLRIq4qmIUhUlESVCifASgcTF96aoyZWRRyjFaSCWFNY89XqD7du28cIX/job'
'~$b64_logo_mor += 'NmygUq1ijKHTSfm933sVL3/FbzE6uhvvHXnuij65oqHC2KnzAjivDFYc1+xM+NY9g/zLM9o8d/FWNrU75NIk9x3x3mmaJ3+/bMmZg2tCqlJ+GRMoZFs1WvvNtUOXPv0ZL5s1d+4JeZ7nIhi8n9qEFPglXcHsAtSK32FlH2N3EaFSrSyWxM5dt3ZtrQTTnyU12Xr98CsTcS/KHW0Uq5T11eKFyzjSQmRwUUSSk9xYm/Oi95cR4MySEcbarmZ6fF41wYocmFE6nWjrl7ArK3yNeeaTPWxF0dRtlKWqHJ07vD94SUCBWJVdqtwBsG7dTNT/KwNwy8BfytWRMfZVaJE/YIq+biVCEBLqJBLxJfPnfN68hdRMcrJ5NoMM05ZJHJ4RtvA1WYEzadeHrSSV'
'~$b64_logo_mor += 'RFFElqW8+vdfzfKXvoTm5Dh5npMkCddc80Ne99o30t/XhxhTVJ2ZYjdKT26px6bGMOViYLvpSiESqBhoRAHghmOl2hwjmZigzyh9VqgaJRbtRm5WPJEEcZUiW9WFtrL9oJt0E4P3nv6+ATZt2cLLf+sVjO4dxRbO4Z1Oh3e84x85+qij6XRaiCkDFYOxPVJnJcCpI887pLR5xy1KeyTloxeMcen8vezIHVacQTWLfO340dHZrw5r+LJfShpERHjPe97T95wXPPOsw48+8je9914KpAg6n777QEXFFF7phcW7WAlUIOc0yLyFzY+oKpVabU7f8NDskcnHYn7KQpyCmDW4vX9+1hKTT/6jcz5XDZdUe4s12oPYgFM1HsmyvllvlVX/2YYZ1uR+AOeL'
'~$b64_logo_mor += 'S3KB9z9dtPXLGiJIsfc6MdD3D7xxObmov9mIM2sVYpR8GnI8GkcIcO8lb2CLqsqqVTPz5lcC4Jax2gqiF9m5l1itnZ1LJ1fUFpTbgtfrqNOPSM5nzBu5Jv4QFTOAiOUkuTyk9dTRoMGN/CebuAOTJ+Q+Qwubm0qlSpplHH/8Cfz93/0dkxMTZJkniQwPbHiA3/7tV5BlKcZK6GsrZ2XBVRKlqOUVYEbRO6ah7VyKNGNklIqBWBRRj0WpGc9gYvizd/0zf/7OdzA7gj7jSArZMSvBI86WoFMkVE1RIEJVCwu5LsiW/GWvyqzhYW66+Wbe/IdvwVpLlnbotFrMmzuPd73r3RhriKwNNj2mBLXSmTwIL3t1pC4l8ZNcu6PJtx8UBoGPnzfKibNS2lrV'
'~$b64_logo_mor += 'uolF1HqXJm9++QlPn/3LiuK+9a1vNRbOmbPklNNOe2scx4OFirSRIkKzYoKQW4EgrqxlquKKd2uKGp76bi1SvPe+Wq3OHugfXjiyO+//qd/gCkTFUhnb+HeJSed5JZVyh2QKw76iOhR820VRzWwiUW7rH6q/Y9t1M8SS/RZxVVm1Svz1H9R5AmemeUEG3h9IgtH9r+Ti7kIpf2jwUaqFt8nj7p1lZeTlubj3Mx0so2HDmbheRPyaNSEjNjNrfgUA7iSWKYD18SsTqVqD8SGN40MbgHqqWqcpO/lPXs390XfpZwE5GcNyNEv0PBwZDWYxyWPcoJ/AeEs7bwUh4iL/FFlDZA3vfMc7mDNvLmmaEhklc8rv//6r2bz5UaqVhCzNujJe+3gTyJQzgSkA'
'~$b64_logo_mor += 'xogWzM2pGloMxAJRUX+rGKDd4qhjT+J5r3sLL3zTn3H80hOI0jZxUauzGlKbVihcyQutTco1sYC9qXJRl/alqrRabfr7+vjkJz/Bxz76MRp9/SjK2Ogov/HiF7Fs2Utot1IqSYWyn7CkGHvRQtXF4dThfIbzjn9/BFo5HDYA//VrO1jQsHg/ZCwmx1UP37uj+tpfRhSnd2tyz+23L77w0kvf1Ojru8B7n1kbWnVVVZxXKZsADGB1qsGdgqTUbYQq3CIKFoEAPkmSeqN/YInPm32rV6s9VE2/1QUwjb118YuqZuylzqk3hrqxmthI4zjWOIqIoyjsOYyErLSNpJpp5ZHO/DP+VlHD6hlw6x1h0QaUCyLLYd6TH9LmKoCER3HFBsN3vz/Q0fuYfY+f'
'~$b64_logo_mor += 'CjjKyN1AmswJqVU5AIjLKvHXflCHVbgwzQ6c8XpcxCqYNMcb+MHMTPkVAjhFZRXi/5hrDjfEz0xpd3dloU/LSUyVMbuNf5Pf49H4ehLC4o1RjvRPZbY/EtQywFx+KJ9kwuwkkkqITLxHvcMaYXR0jOc970qe/4Ln0+l0iKylMTDEe97zXq754Voa9b5C7zG0AIj2bJsKsLMiGFO0TUuQoTAFLSuiiOAErHgSIzRiYSgRqpnn0hf8RrGL85x+3oX0OeiLoWIC+SQKEVsBnHRB1BbfSyHB2ZMlhaJ9wHtPnmdYa3n7X76d9fevp1ZvYG0QjXn72/8/Zs2ahRaizXTpNj7IeqnHFY3qXg3WwnU7HFszIY9ijlsEf33Jo2QKkcbGea/tjnnVa848c7DH'
'~$b64_logo_mor += 'AfwXXMJAVFU+8I13zbr40sufs2DBgpd47zMTPlCA/x6n9DL/52SqzmV61gpHoRyjoTujrK/GcUL/8PCCidZ4smzZoYGMgixbg9/58Vf1S7v1Au9lvUvqD7ha4wFXa2zIq7UNWaX2QFatP5AntQdcXH0gs/EDzkb3OVPZkEd9bxt4+3U7WbEPH+ZJNu77NjEf5DE/16NksWrZfvHEx891eOFpcRQSO096copIrji8CJJERJWYuBITdY+EuJIQFz/vPaL9jyTq7mN/ms2H2tCSuueyV9IJ522/zdPK7sbsKUY4alogrqgxRN6xmZjbAA513s6Mn+/oSnWtCVjh6mbWsypanZfTSX2YB4h4qVCjY/dylfwRO+UuYq3R1iaRTRCERRwPGGLtY6u9n5vt'
'~$b64_logo_mor += 'VVRMFXyg1GvBy+6kHeJKzJ/9+Z9130Sjv59169bxD//4j0RR1FX+6C52MhW/hZUi0OlNUcuyIliUiBCFGQkAZYEEqBrPgIVhSelfOMS5z/t1sjQjTmKWnn4mw0AaKeQaNIRU8ITanSN87YwGMkK33ielGlixfmu588OrI7IxO3fu5B//4R38+3/8GxRklFNOOYWX/dZyPvyhjzHQ30/upvQqy/aDIhGLiKEax4xkEesmc5YsEprNmF9buouXPXo//33HSTKr2s7VVY7Z8+iC5wBXXcqltnAD/wWWMNAvffnL/QsOO+KUpScd/yYbRTXvfeadKxyTRIwJ5A0j4fz50vBWDEbB4aZUQ7oq3bKfpik0Gv2zO0iFRx6pAG2m2fBd1ssetodnO4971R9H'
'~$b64_logo_mor += '8/tNfWJ31dZi20wlqUapSXMneKfeqI/UOK+pizKXd/Iove31H9qt/yJysMW7Nyj4OTzmp7wgPxN2HWIDvcry5eLuXqHJiHJ+Hjp9zDTfgRpD5DyTacadCO1i4vfuX7WskXZTPmHPagpyrYZtIQ2EpZGlL827EmvT3v0U+6+HBNHVa/Txfosnd/vyLqkkmHZKhhIdpK7okxjbclx7watlj6oaEfGqKiVgTnv8DC4E+7/eymn8zapfQJ9e6b6w8pcEbrIK7QLcumKSV7T+DFP2e2lRrVCDM02+IH/Bdu6iqkNMsJucHONDrDNPj6XNJLFU+KH8G5NmFzUZJCftpqKMeiZbTV7w/Bdwztlnk2UZYoKS/l+v+mvGx0apVxtdr7aS+q9auHsXM7v3hpai'
'~$b64_logo_mor += 'uTsqGrvLnrZIQu0tQqmKZ1ZiGWqnnH/li5l79LE09+5Ftc6Rp5/FUbMH2O5apJElU08mBuchLwDOCYgrXhsTaollRFKqXijdXrZyzahV6qz+3Bpe/4bXcfY5Z9PpdAB49at/n0996r/opJ2uEgsKrlBfKWWiEIhsjHrLtXsmuTLymDTHTai89qxH9aaNc+WxsdkMJTFZJ3opwlXX6GUervmFBnDr16+vfP2LVy1a9tLffU1//8CSPMtTEaIpXaUgW4K1OO9DNOd9mANFUaM8TYF+F06gpZBEYypib/T3z7ZElW2joz9VK8TRr1zVXrFiRfq7fWmy+dHtnSimIZWKahJFicu0OZlpK8rU5Dibi/Opy/bufmhy7srLRPYjB4gIN9/84firf/KZ7s8X'
'~$b64_logo_mor += 'HT8hS097XqXlMHa4z/3owa+Fi8xlxSPWApdx1FFEjXRRpe/wuk5MVAQgnpzsTuSskWpfp6672UOn09DK5KT0Nxq6aw5UxsPjm82mDA8Pw8jUe4qTWLI8M1HSkjytaZZlmnZSjeZEvtPpV3bvAqDdGNCdO0c8ax9Lr/zNK6V6YVVOPvnk/FBFrXUFIqvQPQs41ign5C5EZNOASC3K3KMx/Pp5fyBXH+qiXbSXqKJy60dujZrtM4/L4GOVmPPTjHzKxmS6T+rWASw70O+KyEuFC0stCTn4VkHUg1e+V6Ryi7csesgbnJ/Bc/Cner2f1+KwQg0nI5TC1qvQX6Z9YlQirSD+LfxolsLZjgxRY0pxvoqp8DXzTzyqN1BlgKaMkRPMPTOfYjWmn7k4MnbJ'
'~$b64_logo_mor += 'Jm4zn6ciDdT7os4UIhTvwwL+u698ZUhNOUe1WuXHN9/M17/2Tfobg3jvgrq+gpiSkBDepSn0LKfwTYv0ZJGmFCUykBioEGj/iXhqotQ1Y9AIZ//6b4aoL7LgcoaPW8rSk05m4rYbmKhZGqpkzuMwOBGcVzIfmsad0dD/VuRdjCq+p32rdDI3RQozSSpMTkzyvve9j09+6pMI0Gm3OfXU03j60y/n85//QuEI3iMKtf/OXIQ4styyO8a5HLGCa+YMRrm88Sn38RdrLzFgFBdd8pZjrzjsXzas2hLc11f9IlIjoqq85z0ra5c+/crnzVsw/9ddnufGGKvqC83AoG3jNIS4IoLxJbkERb24splaQx8lUyymQlpNkJBuo1arDzaGhhsPN5s/9ef5rVl7'
'~$b64_logo_mor += '4ke2t+bMe8rTTmi7zhzF9gnYpvoc79K6dx4Tq9jEx3HSnm38nslHNzz88Ccu23n0K1e1Aa6++uqotfbj9dHrN8x98V+8fkGuUaJIpJWKVYOtpyLWGr3iiNO8y3PUJpoYq04uEu/DhVSsNeJNf90bl2Zi581Sn+VGJBITGzXG+Fl6pDrnkCgSn3kz26hhKNyIxhhVVTULY++cC7svS+S9rxmIcvXeqs0cLrc2yTVX1SNmhySI8V6XLsrcU09or9+5eezRjz+25y+v/9Doa563ovWRr65MRWRaUX9X2cNzfpLQl6akTE+ey1crRM0W37vgjXL1ihVqVh6IXaiPTwQKsk80I4jqY+pkldxz/fv0H9Ty1W4ZfDrMTcF2UpzF3l7s7vd5HytWhMjruvdN'
'~$b64_logo_mor += 'LlLltDSf2nMeJEK37ZSmWH4MUySVWz6ic1I4IgMkIxaDGMVpTCY5OYBRjCv2f1EF20nZcekfyKaiwWZaYFXeOdd8QA9PIhbljlyVLE7IXIa3gs9yJDbYvGQSOzSuo2N72fist8pPrfu6epnaZavxvRumq9+vfVXLnGbGYBIFrDHgfSGyDZAbJAbaaTBXsXFxHjIwEU5C4g+nGGOnroF34e+NDZoj6olM8ZmcQ6xF05R7IoDlrDGA67Ozzo00PhLILZGIOmnIMLfzVe7332dQ57PXbic1zUJN1ZBrRk2HSaSKwXIbX2BMtlD3QwEEJTAeYxMx2RzntFNP5+lPexpZmnYVTf71Pe/Ft9vUB/vJMo/raqSUwmBld4AWbMqulwGRSNH7FoghsUBFIBGl'
'~$b64_logo_mor += 'LkoVpSGQTuTMPeFEFpx5AWl7EpskoBBVKhx1/gU8/OMbaFvIRUktpEXGMtIQCXoJXyNhse5ukZQutWqK/i+FPY5noL+Pr3/t69z+k9s54yln0Gw2AXjF7/wOX/jCF8jyvABqM9WH1WOlowhVC+tHIzaPO44cFDKgOWG4dNFunn30RvneQ6fn9boO7xqrXwR89h7u+UXU4QTQG264obZ4wQknHbd06RviJImKnjfp9reVDVHaLZwK4tUYY0REvA/SMwpiRboi1qEWV+jyFsJw6j1JNenvH+gbGH/ggZ+KQKNXXx3993c+MvSsN/z93/TPnf9SRLx6iUGL0q734FVMof2M5MaIaY3t/fj3Vr5ulV6tOazlW/etXXzCFa958YLjT32JTapHajD8FcAY'
'~$b64_logo_mor += 'a/EBkAsJy5Jvq10RHBFTVFspBRfLNVn2yUpI8TTFXJPydEwtop7ulk8FMOrVdinGioqIFyO+G/lI8Xohy5ClaTaWvSDfumz3+P2P3LPlu2941t9e88k/+eSeV/zzKyYPtu8vF22Biw8lLaggzoMRvr5ihZqTTw5s/QPOskOIFn5o2OMCqWOqm4cnblEQ8NYQ5Y4H8zT0qe3v5l62B6ipnxdHzMtyMtnv+Q/wGppESJqyzm1jvfSkOduOtyWWt7icdlFFCVc4KyR8i/xo0UDjxFOzwv8HvGv1aszy5dN0rViBsAo1wj8I/CZK0wi4wNXTnNDj6aSouwASgc9I6xUuB+44dM1MlfAeg0/Etf+qp9uYp3nPxQgnOGVBYqlI4Jh1DV7yHpWOXBEbFzPf'
'~$b64_logo_mor += 'F3FNVNxLBQjYHqFuVbCm5zr48KhCB8SbCFHYXol5WhSi8WWsASzxJRE142jnAlFN+tllHuYa/+9UaJBKi46ZLG7UoGfiJWfAL6Ku82jKKHfLNwh2GQ7EB18za4njmInmOMtfspz+gX7GxsYYGBjgrrvu5gff+jZD/SE1GUnIj3cdwIv9S2/U1hUyLHvWCo0gK0LFEhiTojQM9AGzrVLrKGe86LeIBobpTIxBJe7OzoUXPZ2FH/5nOqK0DEx6JTGQukIZRUI60hXXRwqQKxQ4wppmwpUozwwFIBsj7BrZzSc+8R+89ynvwRpDnmdceuklHHfcUtavv59KUg2MH2O67RAFROK9J7I5O9pw9w7HkX0peeF1l+XCy065hxu2HKlpNodqZn4N+OwvKvug'
'~$b64_logo_mor += 'd9+dvPuLX5z3W7/7u3/Y19+/xDmXGzHGqIZITGQf0k3BmPRYa8dHR7fcc8+9P3nKU894RhTFCYr6niWilInv0lJVjar6SpzU+oaGZ+0Z310DJg8JkEX0X7/wDvvc33rb+QPzDnuFjWMztcP0Qf3Za6Qarl9wxVBrrI1yfGO0Fsdchv/Ke78zd/GJ5zxz4clnvqNabxhXmGCUEapIj1/U1NkqVHd7Nj1dhwsTir2lcwV0ezm1N46Xx1fK1Icu5bJeO1XbCr2YAKZoYy5XfS2iaS1a5SvVyhBwxKw5Q+cuXDzvpceefOSXvvOZG/7lE//ni/f97soXjj5R7acAS3/LR7Teyjk7zx8PSSrIAaj0KkLUSdnrHWtXrSrqUj/DWHMysny5uOver3NNhHFu'
'~$b64_logo_mor += 'CoRKIDogyCk+jsA5brr8LbL3yRZ0xV8eR4YsP3i6TxWNLGTC9ZevklxXqzXLxd3yEY1bjks18OLiYrnqrTDuQ8ZR0Dws2Lf0biimFb2tEn/dx7WfDucUfX4J3Yb8Qi9z6noo4K0lzh0bt2asL+tWh5o2Xi7ifvgBvVTgLQLPSmKqqpA7yF0BUj3+aXKAzU/3lpkqxe+rLFRs33qhoIwtetzb8IqvJNTSlPdc8EYJu+Ll4GGFQfUCr3mxVFmcOL6nHyVljEhrONtBy/iquLE9ngazGWY+G8x1bLf3hPRkzw1vjKDqGRoc5tnPffY+NferPvMZxvbuIYkjrGihJxmo/ZGBWKQroxUL4WfFEQlYU9L6S/ajEolSNUrdeoYrykLjWLpoiKXPfzF5miI2'
'~$b64_logo_mor += 'CnPLBmeEgVPOZPCII6jlKdYabI96aqmIEhEaweOicTxCiI2RyEBsQxRZSoWZ8k5T8Lmjr1rnO9/6Fnv27CGKIpqTkwwODPKsZ4dzYawJcXYRtYWLXcxAVdTnZB3HPbsUUh/8tVRpOzi2v8ULjr3XtNIKdV+54BtvovILYFOKqsr7v/KV/udceeXz5y1c+CKXOydlrb7YhopIMAHrMU0AyF2e3nrbbd/4zre/c/3ExOSItVasEe0tFKj3ZQI6FDyK9TxJKjLYPzR/69bxQwdk72VOY1Z9cPHR50ZJYtT7FO/J85wsc8EDEPXG4CXY9XgF9d7pjk2PbmjMWZIAUaft58056viLq/WGydI0xTvnvQvlWSPOq3cecd5755xz3vvwdXGUPxcVZzBO1XlV'
'~$b64_logo_mor += 'daBOVZ333qmqc9571fJQ7733Xr3X4j+v6oDuc6uqQ9Wh+DzP1Yf8uXfeOa/eA94771W9U6POqHHq1OVZ7vLM5S53abUWmyOXLlz+669/2rtTb4/71J9+p/6EsVRBXGg5ThTh2EKeyzx+T/84pRKfxIgKd1+ym0dLHcufU17hrOkwOfcDI9RwQ2/KdV8SDf7uFZoI5sI877a6Hiy9IbkDJ1wHcOsIRoGO43iBE9Ps8VJmImHelYeCN4L1ypYs4q6SbDItwC/kxsRxKsJRzpMVr+aLzIIXCVUXmWqxcLFFUW5Z/ifSWr1M7bTToeU1FLjug/qPxvCDasILgLjVIe2kpM6RieBMeG01wW+x+3lLI8zuzwqPQOk185hSYgwpyfI5ysfuW/11saXaybi5'
'~$b64_logo_mor += 'GvFhXaHGaJHj/ePq0w4zYk70ZKrqTEKFO/gWG/Vm6jpQxM4uJEJFejapnpoOkojhbvOFrutgd2ZroM5PTIxzyiknc9KJJ9Fpt0nimJG9e/j6176CtZbcZRgtgE1KQNMeMFPigsafiFIxnsT4qccULQFWPbZ4TM0oc6uGRbnnpGc9n6ElS/F5jgm2ZCAGzTMqc+Yx7+yL0JbiRIiL17cSNHcSURITXqcE2tgg4efSbUmIpIwmtVBDCSBZr9V46KEHuf6667FRRJZmgOdZz/w1jLFENsbaaJ+NQ0h3hsXeOQc+5b5RhbbgXLiqkYT64EtOecCcMLBDJR0+9u7vX3piyFas+HkBnAB6/Ze/3HfcSSeddtQxS/7YGBOVxVCH4owULQ9066wSEN/byNod'
'~$b64_logo_mor += '23dcf8/d99w6a9asdqvV2hNy6oqIaNkALt2GwrBNc1qG60LfwMCCdp5XVdUeSvF83bp1cd/iU2ZXGwOnlS/idSoD0N1QihGxtvwmSjudiR2PbdpSn394et9911fM8Pz5/bPnHR+id2NUSoXNHgp+nndp+gXtXBARo4iE/bLkPhenbirm66H2q6oh9MNLCPvCBCj/VotCHqWSfdjndpXsy3lT7KrDGuF9YOYrgkO8+GKKiYhgFI0UxDnXmTN/6MLn/u7Zr/r+5+7of8Loqqy/KWdXYhLdj3n4hPUvQaOQnLhBVolnzc8uPrxsGWUUOKWkchCqSxFZ2k5GBw0At+xx9beQGB6Zy3EIJ2QlieYg4ZMxRFnG1iQOADe+tIgohMsqMX0ij28zKDqguoeA'
'~$b64_logo_mor += 'VmJElBsuf63sKmqB05rvJVHGey6oJsQFaBTWL/u6HejUv6a49W4AmHvS9DbF5fu6+v3ad+0H+a9qwtvw+E6ox1JYJlmYeu39D0+h6ckTH2V01z2k+Lv9nqtnN2YA5/LsT856rTQBTFF/w2q01CBzQPOIhDG2cTufo0ol1IOMkksHQ0+0UTzrAHMYkUfYoDcQaYLXvGDKBamm3OVkLuP8886jWq3SSVOqtTq33XIr99+/nkqS4L3HFD1rlVL93xS9aSZIbVULMeSKBNHkBKVGUXPrEUqOCV8nBvqtY14sHPMbLy/IJVGwrSk87NSFu2Pg1HPIWiEFZNRTIZBTahaqVsPrGkiMUjES+uXKKJJCm7dgcRopRZqlq1mZupxvfP0bgdkTR/gs45yzz+Ho'
'~$b64_logo_mor += 'o5eEWmAUTW0cynYDH1wHnPeA45ExTyefkiaLAnmaWbMdLz39jrzpKsnu8XlnAPyc6nAC6JZbbqmv2/jAYWecffYbG339RznnsqL2M9XybnrjcgMeFSO22WzuvvXmGz+/eNHi9ZHh0bGxsS3FDlC990WuoGdr3TNby4W2Wm/MrzWiOtO3BhKAhx66Ppqz5MQjk0rlxOJ8mjKvMNVUHrwCjQdrrRprpN1qb96ybev2OfOXNHffv7F/7hHHHtXo6ztKEBUj0uXVex82Hz25FOmGrlPrUilCUF5fg+n5qAFzTE9tOZiJ+anclxTpy+J+KhCxKx8ioojYfTJewW1Dy6bFkAnodQ0tauMWxFprnfN+9vyhFz3rjaef9O5nfqp+ILrHmjXds3u+TId1Id3U'
'~$b64_logo_mor += 'k8kciAmL/5qfOVceoocffpDFwKlpqGUddG4oaGSxHh6oWe4NKbl905Nl/U3g7EpMDSXXJ7D66VFq8UmwwLz5/FfL9hUr1KxdW1xAzzO63UV6EKHoEqTEre19L9ND/MJvWrkwtDMd/PWAqJ3Sscr1Be/XT+fcF8SZemL4dCXmZe0O7eKVDko2+kXpkPrCYDbP+Nhlb06u1dVqZZV4s6zA/khr5yZaF4/zEQn3cTUtdlOjgVFLLim5dNAeIkQwOoF+htjgb2Bc9yDe4ItK1FSKKkMQLrzwwkAXL9oAbrz+BlyWUUvibiSWmFD/qghUC43IivFUjVC1QqUgkdSM0DBQN0qfhYYNv68XoFgV6I+EWscx/NRzGDjnIlyeI1FEiQ7qHOocLm0zeMpTqVcT'
'~$b64_logo_mor += 'Epdhixpe3ShV46kYoRYJVYtULJIYlYotojx8eN9SHtJNZ1p1iHpcHmQQbrzxRibHJ6lWa2Qe5s6bx4knHE+nkwafOMKi5IuFMyjIlMxNZWcbOl6oRhAnYCOwsSfVCucufUgXD+5kW3v+qfvu6X7WtUSjq2+8ce4FF1/+G7PnzXu+cy4TxGiRVi8ZoKZwBrPFXa2qGBW57957V+/as+vHZ59/9k1RtboDZWt3+7ofb9R3QW7f+V+tVhbZKKmtW7dOpvmmARjfOl6fteiIk2wUL/Te+ZIXTC+ho4Arjyd3YV5OTozeMzHZ3H3uc57TeWz3zqG5CxcfZ6NotnOuyMROFZpEC7ugMroyYLtC4IWbfLmV7VYP3JT6TQED2gPwXUO0QmmgfM9SEpmKAM8U'
'~$b64_logo_mor += '+RwjAsZ3ba5Bu2IEoTpTtqJMbSCstRhrcCFDYFD1lVoy76TzjjznJz/ekjy+t05l+RpxV79/e5/COVk+bUqIGkOcZuwibd4SIuufkcK+pkv4ODeKmAtkB8Lb/RrMVQj1N4Hrz3qtNFevVnuAyLDco11kzLR3U2Wp9doCKMyqVeKvfr8ugMKF4CAALCFuj9opbRH7o0Opv5UR1Y8+pIepcn6aoWEmPimY+jjCKNzbP5f7DgT2Bzz1azArV6Itx0cqCS/oZLQCJeSXpzuq4KOIpNlmvU35S12hputVWPa/xa56RtjtWUblMR7gBq1pAyEikoiMlubaKdQ6ws0SSRS0JbXOPVxTbieDxqIpCCLG4Jxjzpw5nHDiyUw2m0XTc4dbf3wTAzawBGvWUDMh'
'~$b64_logo_mor += 'aqub0JxdFQ3fSwCyOkqfUeoG6gWJpD+CPqv0GU+/VQYt9BsYMEoDJZlQFr7497CVKrg87J5dTr5rK945xDu01WTw+JNYuPREhnJPX2xC5GaCy0DdhGiuapSaKA0b3AkqUqZMffF1kb4sGJdRQYLBO2o2YvPGR9m8ZVNIU2YZzjlOPuUUsryNy3O8FqDmXQ+Zhm4WrK2QRwlxPSFKwCQgEUqaaVxJOefIO9nZik6IDKxh2c/aJiAAa7/61aFZC+dddPQxx73JmEA1nKrrTpV7nSqqDkwgllhr7batW2/+yS23XHXaaWeuP+yww5pU2J67/LE8z/3UChyEvMtk/BT4TP3fmmjRrDlz57BzZzIdrp2IqKqayY7298+ed3oUx1UwTlUlRDL0iHaHuapB'
'~$b64_logo_mor += 'NUe8c+zesfP2mo12sWmTcVKbPWvu3BOttaYXIUzh8BlIi6Viqe4bzTEVJboyJLK2p4peQFBPo3vZF+qt7emtLClHGhQz9/HVA4zpttBoWanvcn2CHmhUqM35blrU71OTQgJRZXDWwJJonqt776PeMFQLZf04mncqyjEuKHuYacwiX4lADLdf9KbGY6WO5c+Gb8VTGy7Zp/52sAhJkdyDeH74RPGFiPgb36sDqlyYZdMGcdvqkHn4EUD/oq5I8xnGcJjqwVVQCpKK8cqDI4YNh0L4KCM9D8+tJsxXJT/YuRDBR2Eqrj1luaQHAvvHtQKsVrt8ubjrP8TrqjG/3U5pFwkzmKYD+8+iTXpAbVPpbi46KK+74E9kz5qT6dZ4zSrEL+MNfag5NqNDJJE8'
'~$b64_logo_mor += 'KDcyLtsxVNQUN11qmuLx3Vut3HPHkpDSZGt8P3GUUNp6iQjGRFSSinrvOfHEEzj+hOOo9fUxNDyLdqvJhvvupZbEWPUh6jJKxYTaWQl2U/1sIZpqWBiMlIFIGUxgKBGGI8+sSJkVeQZjz+xImRUpUZpTmTef2ZddEdJ8NgID+aYHaP3tW8Nn0dDPFw/PYvG55zHfw7wEBq0yYKHfQp/xNIynLlAzAdCqaBeMawYqVov0pVKxEtKXJjQaxgKD9SrZxBgjIyNEUURfXx/WWs497xy08MXLC5DTXpa9BDKMRDGZWvLYQhJTKEqHaozL8W2Rpy6+n3nVLYdlf7UieTyt76eJ3tZXHnpkw2GnnXXu6xv9/fPVay7GGFMwDrv6nDrFEHROVURsq9Xafefd'
'~$b64_logo_mor += 'd3zgsCOP3HDWWWeNAgxWByfaaXundy4P+staCHCXdUf2iepM4SQRx/HswaHhOQ+MPrgvIDwJMG/YsCEenjNvdqPROKX3lhCZcn7fJ0gRo8Ya2+509mzfvu3+OfOOHL/pscfi/qHhufW+gRPLR9ki7nKF00Y3DlMlaLQEHn9IZU6lIrVQ81HnQINEuJX9UrM9ny30kJZ98zr1MEWs7LsW5bkL6sG+rNIZphRUwakGRBHp2jJ5T5ln6THFAzEM1BpxnVv3mzvlIuo4v5oQw/So6wpYC6rBG23tSn5m78Lly8XdvVoTAxdneaERcPAFXUWI0pwxr9x8oEiyBPE85nRh2iDurcUiPDxvIhBDxh8rbl3HxZUE6faHHDx9igg/ef5rpakrdNoizWWkp55n'
'~$b64_logo_mor += 'lQXY6eBF7sDlIW08ndTksmX4az+iR6iyIs3xjzs3TwJyBQ/NwRPojR7kkLBJcPsfqmS1CnGW8b6L/kCu1gKEuzlYgBrnDCpubq4OJx2zkTuJiXDigsg6ZqyjrdSInROS/+GGziTDqGGj3M+k2UXFJojv2ecKKkaIjGV4aJhrr72OVnOSaq3K5o0b2btnD9U4IlYfop+CmBEX58rIFF3eUKQvJUR0VaPkzTbioTYQE5vAZKwYpd9AnzVUxnOOXXYllQULSEdHMTbG9/XR/Obn2HnVZzjyLSuJFh+JzXMMsPCCS9j66Y9gjMPYINDcIvRqNXFMitL2Stsb0rIfzkpI8xBaCbwIuSodAlFCLMTGEEWWKI/48lX/zcaHHmJk715sFHHf/etJ4krw2uvy'
'~$b64_logo_mor += 'BrRXxbmw/LGoFTQORT91YcqoDxvXTo4c1jfJU+ZtmnXcR84YBHb+DAgnqsr7/+Ef+p52xXOunL9o0QXOuVyMWFN0apYyaqWVUjdXUxRI1q9f/+ndW3fc8rLf+Z2dZc2kXq/TbrZHvWrbwkBkrEO9+HJhd72UecGrFxHxcZLUBgaHFm7buakOjD+ZNJUW1P1H7767b/7CxSdWa7WlzjtfSNCUCdRuFGeLuySk0iytZvPRndu37bjs2c9r33L99fPnHXbY0ZVqbVFIT4Yeg7IzREURMao+IJ0RI4jHhQ4IsWLUqevaPU3VWIKqS7exQsI1NZiunqnVqVWxVMsRBGNQF9ropwBR6QkRwvyxYvH4bvdFORdMGU4oWPUFZHvyorbicl+1cZw8UY3HCBcX'
'~$b64_logo_mor += 'CZxptcEJmHbwML4GYOfJP1t6csUKNatWiR/fyTEeTlSHN4ECf7AajSYRkjnurSU8DI+PJNeGBdsrXFCtEHdSOvTIGT7RlIsjyDvcduLbZFxXqGElbvXJatnFhUWJdlrnqigkXntgdueTtwfc/X7tGxHOKFLH5iAXRRXiLGePcQcG+wOlJpcvF3fdB/WV1QrzWykdKWtuT765UEAqMfH+Kd8enDgIC+CJz1clgbEJ7plb5a97U5P7AFxfPDwkzsyyWL+Th5lgOzE1MjrlHfCNXDqnWbFzFfUqXrzm4B0ihvXxdzDGY4mLFJWU9SPxec5gXz8/WnsN133/+4VKvycWTyOOqEWW2IaaWVzIa5V9bZH4gopDF7xqQCMSBtKU4y89H6kPcN91V9ORUMWu'
'~$b64_logo_mor += 'Aw0L8yLPgjk1jnvp7+DTFONz0jgintzN9q9+jq2pMvyj7zH3Za/D5eGczD7zXGYvHCJLR/FxaI+vIWQqVDREkx2jdMTTEUNHFVfEtbmGBgoHpF6wxpB5xZuwm7ZWaAz0cdXHP8JH3/c+OgodwGLpHxzqRkC5d6H+VpAApBCSdljEuFDsMgXTMOs1WRDiyPuzF20bOG7TfcMPwM6Vh6wzODWl1q5Z03fc0qWnLTn2uFcX+qASZAiKRbVoalc/1V+F4qMoirZs2XTT7bfc8uVTzjhjs4jkZWF6zpw5zb1797bSTtqqVCoDCHgXnqPrGKFlraq7MquNLPW+gUV79ozIwT5SmZ686pMfm33KkqPOTZJkWFUzKQxOKVovRASrWrI5uz1lo3v3PoI1rUWL'
'~$b64_logo_mor += 'FjGeTg6eMm/esVFk66hmRsT6HlApO6sl2O7g8UVK1doyXWis6RrjlqlMY0xB9wpc0fBdKUgeNnROpPtJe6TbFGOwYLuRngk1W9QjhddidwHI1RfoGHiZZXq1iAldYFkhpT8f4HNvjWi0rjpV7yw3KNe/S+d55ayiL0yms/paS5TlPJLku28q2Y8/C8BdBmZVmIbn1SpU2h1SnZ6SikYRZI6bz3qtZIUPnNsP4Mr3djF68JRnT3QIEvrWbl2EPUsku/pDejjKqdl0VFAKUnQ7ZTIqAG7adcqiuXtvxAniOSL33Tj+SfG+EhOlGT+58A/ZpH8YUrNPRg1Zvhx/43t1IFVeuo+yy0HAzRgir7h2xlqEjabQwi+IJmWrAGKKTZPidMrwoWyBzjFkokGH'
'~$b64_logo_mor += 'vthjilckd/SJ8oETfz9sLvZnnUYAiUZDqK8J4rfJfQIOSxUljxQ3oeK/6tVf6AtmpC9uxjQvZPeYxOYRcZwgCnmekfmQwI7FoHFMNbLUrA1Ueq9YVSTr4ApQMxEkNmhK0nV8LlKThKiu5qAmEI/CSRedym/8++egb4Avv+TZ3HP99WT9BnVBHqzSyZl70WX0PeU8XLsNNiKqN5j81jfYed/d5LNg7zXfYe7LXgfW4vOcyqIjmPeUp9C55Wo6VnC5o6KGVicnz6AqUAVSgbaHpofMCF4MDkOKoeUU5yB3DlfwcI0okhsyEeI4om4tkimx93ixZJ0Oxhic92R5RppnIf4Xi7WWWqWCV+luAHzmwdGt+4SdnycFXTpve/WPz7lt8Jvfh5UrYNWhC8Gp'
'~$b64_logo_mor += 'Pvxw9ZNf+uzhz3nJK/6wWm8ckQc5LmMIBCJrC21ab/HiS3q62siaycnJ0dtuu/0Ts+bNe/Css84aLZU0Almk6rJWa6/zbq+IzHfelbp5+6QepYeRWM7WWrW6yDVpqProiWSlCgzRxx57rIqJ5s+ZO+8UU9SAe7eMpoiOfRl1Bnd1yfOc7Tu2PdwYmjvx0EMPxdWof/7g4OAJxhh8sXJM1dlKVmNRjSzx3jlz7733rNu1a/fdtVqto6o2z/PE5XnsnKuKSJI7F8+bN2/RCSecsMRaGxY4101E9jJpxZiuNooqSrvd9uvW3XPf6OjekTiuqDF0BDIFZ4xxgInjePYRRxxx8ry5cwec865oFSiKFT3hnPTWUcO/ExOtkcZA4rln39074LTGWcawyCuZ'
'~$b64_logo_mor += '9ETETzJcEmOd54bz/nDO2NUrNAq4OtWGsHIlsnIluvIAYsQrix6w8neXgbl8Vbj2KrzC+0PavEmWgxqufhJmpr/p/bogVZ46HXucsv7W7pD7ou2gHInjLBszq1cF5cnqb3GEyXPWxREPAEzXJLUbdXouqleIm51pSacFzzrlRyKixXV5Qqm2oD8q3kV6cWQ5oehvM08KboLaQOvfrfDyS/5AvvmLJZqESPZxNFGAzPvDYxJJafpd+oiJqSCIiySxqv4HI5XNd0gmQ6oO7x1eHU5zDj/8cOqNOhTK/iISoo+iMUWMENuIJIqIi12reId1OXU8NWuoR0rNOKqSU3ct4qyJugxHMDStR5aqtVRMTF8cU00qxF64+E1vxHfGMcZz5ktfxp6brmcsVjL1'
'~$b64_logo_mor += 'QcKgBbOedkWou4lB4ioWGPnif6JWqQwY2uuuJ9v+GGb+fHR0BNs/xOBTz2Pkx1czqwbWCe0Jz+wFi3CVGpl3iDicy+moo5lnpM6BOiAnFWXSw6iLaEmNzNZwURWJqjgxtHKl5Txp6NcOCao4xhpbqnfgVXHeddX3jbXs2LqdiV17qdQdNsvwuU7JlamIKZ1eER2od5Kzl2we5PvAPYecoRRVtf/17nfPP+eZz3r58Nw5z3e5y0NmS0MPoZlaEF2hGmWNpWgytps3bvz8yI4dt77i937vsTKiKp/89NNPT9evX7/d5/lW4PhujpNeUroSTMC1K6QNUK/V5sdJUjt4xUfYvHlzbWBwzqK+vv4lqooVEVdoIMg+UvVlv52otdaMjIzs2b1958Pzh4eb'
'~$b64_logo_mor += 'mzdvntU/3H9MtVZf6r1XLdFWlX3erxahq1eNosg+/PDDD37ve9/92Jzh2Q8mtdp4LJKptQpYnKuT57WmcwN33nnn8Jw5c161aNGi0/M896bXeakstoVMcRF1eo2iyD7wwIY7f/CD7//X4sWLJ6pxPFqtVkclilJVVedclHfy2u49OxtbNm267BnPfOYrK9VazxXQbmOCKZdvj6BGw72tjOwcf6Ta6Bs/5SWnpKUO4rIpivdl1RjTSrvmFwclEBQEom8DXL5K8gOICGuxCXvc3/ZszhRgFaEBe+983mktl3UyMplm9GYMcZaxqRYHgsn+kWQJ4qnhFCssmKbHnY8sce65w9eDPU5Zf0M4J7KQOzx6UKAMKiiOm6aiS3HTBLhS/+1y9dOktSqmk+Gd'
'~$b64_logo_mor += 'hPaAg6aNy/qrcEk9hqbr6s0/8Wt4NKoQtTr89SVvlG9evUKjnSejB2KGrnyCrznAA0sBa9bAspOKDdCTMEBDftnkcyuuwV55QMdlmxpiVPJQo1D72fFsb0uQCBSvHrGCZsqHPvxhLrvsUlqtNuVO03d7daRQ6CgYZ90PHogqxnusEaxrQ3MHjGxBtt6BefCrMLkBh0FNDVNdiAwcjgwejhk6DK3PRerDSNRAx7aRZ4PMu+BClpx4tOzc9DATNctky1OdP49Z512ibs9jSNzA9A/SfnAdE7ddQzwk+ETo7N1B87bvMfj0K8jHtoJvUj32BJyDgQrUvOLrczjrI5+g1ojQyVFojyKtPZCNQ2s7OroFGX0U09wI2ka9xzeG0MPOw896Kn72KTB8NNTn'
'~$b64_logo_mor += 'kEcVFLOP7qCxppuOU3okq4Asy+jv7+f3f+/3+OSnPkXFJtgi3YWVbppMui5sqpEVia1r/BRUWxHQH33hU7MWHnv0JUcsOfbVkbHqvBeRKWnEch32xc1kEJzz3loTjYyM3H3PunVfP+HUU7upyf1SBs4512x1OjvKXbPFiusW3wpAFESRfRL01Vpt4eDQ0OPJDwcYO3fu7Fswb96Saq0233vvrIQuMachV+cL7z4RUSsWp0ERc3xsbP342OS20848dvSOWx844YglRx2bVCtzvffOGCNlbVC7ucOSfi+IiDrn2LJ1y08WzVtw/0mnnXbdySef3OpdoNetW1fPsiyy1lZ+fNuPT1LVB4DTw3pQdAVA0VksPX2RipFAYBkbG791/uzZtx922GEPDgwM'
'~$b64_logo_mor += 'jCxatCj33uvu3btlwYIF5sEHH4znLph7+MZHNs5rNluT9UZjAI/z6oRiwxQIJg68BGJMUWhvTrQmtm/as6EiZnyfZWg5/uoVV0cCFzg/PWWPYtGN2ikdo4xe+0FdkntMLcEVPCp8jJoMyRVTqUA6gRiL+BiVjNwmOBMh2QQNFYYRjt8r/H4Sc2EnfXxktH9/lUypobpKTNSCb5/1WtlVmOe6fUuM3cX/3GoFmezgCTQufTKGqLWQe9Ze/kpp62q1LMPpSpXrP8xTcj89FqbQdRj/0SGywERE/A/fq3PxnJ3mXbrCwcA+co7HGhG3TittvDw01V//Qc4pkiEHTbmacO13V4Uv3r1ak/YIuhOUntrimicBtTUHJtLo8uWHxsCNCtZXxUrEXr9RM2lT'
'~$b64_logo_mor += 'oargY4fbVPP931Avh6tVMRgNeolBD69Rq9OoN6hWqoU2Xsn+mlLi2L+AaFTxLkddjqiDNEMlwqMIOWgHmCQ2EUgKrg/tjEKrGijWakLAlHSQSg11bZJ5izj80qfT/o+PUxmI6Z9oc9Sznkk01C/Z3p1IvaOmf5DR73yerNnE9Uc4gh3Onuu/weB55yLtEXw6QWV2PzowQJpOEufKUS99HgNzauTbt2DyFMmaeO1g3DiaTSB+EnUTaN5GfY5Rj1EDJg69RibwktUqJAmSVDA2KW5Nj3dTfW4ly60caZoSx3E3F7SoIfRFMNEJ+BbWpoIvV7ISBKx30aECnIA+/PDD1Zu/+fnDL33hS19d7+ubk2dZJsZYnZLOCglyl0uh8I4vbFDStNO6++47/7tv'
'~$b64_logo_mor += 'sHbvueeeuy1gdU/sUIgR79mzZ6Ld6WyZiqBKa6TiAVpITE8JVouIEMXxnOHZs+d89bGvxkB2oPJzUX+zX/jsZ4dmn3jiCVEcJ865zKna3v63EqiAku4hqp7du3ZtSKrxXhgkd53Zw8Ozl8ZRFOdZnhHo9T1swyk9lEJV2UxONifGR8cf7O/r23HKKadMHOA9TgDcfffdidWKViqVhSX+le7upqcZ3GvpEyiKYFutVmfXrl0bbKWy4dJLL330ia7lt771rXqtUbNRHFUA79RJb9+2MR5coUKDQ8SqsVbaE52N6+989KGnnD6/xZf2rb9dO1+PUOXE7EDsuSfLG4FV4VNAGgmaZ10elSdFXWE4kbYRjRBHsQwIzuc4MoSImkA9iYlUodMpUmTT373Z'
'~$b64_logo_mor += 'NEe98rknpiJ2STSXum4AfZCn9Zg8TN9rAdbORS4X0Wv+VY82ljNynda5UiBOM0arUrgQTLNOWUadEnOWOYSoM46I0ozbzppSS/EHAVG94cN6FMKp03JWKHfDgk56snOWS/pzyUOuCq0K69ah0201iQAsxigZe2UzQYkxsMDAf/sa/nPvQo5Z4n3uVSQYnEowrHQFIaKTpoWoq+K8DwoJ1iDGdCWY1Ht80ViNeow6jOaQtdB0Ep82Mek4+A644CEnNgLfhmwCbVfCzlYAzVHXj7gaJophN8x6ylNUPmOpOCfDsxMWPuu5kOfhZtYO2Y6Hmfzuf+MiGGsHeYK6gdE7b8A99iAiBm23qVYMs48/mu0/uZO+hbOYd8E5uK0bMJ0JNPd4zaAzio5vQ5vb'
'~$b64_logo_mor += 'ob0HzUZDD5iAdyZIZaceyR0uy9EsRdMUTIYWhp9SnBNXsOYERYzFmnDeFCXPM5yL8S6kx49olFFy6LETeml2dNVGXSl0dWipSfnPv3v77POf9+Llc+YvvNjlLpMgsR/udCMhzkDpdd0WEbXW2ocefOiaLY9uvenM3z7zod6oZX8A+tjHPpZOjI9vT9NUjTHSzfIxtQYbG6n3PvQRGMF77+MoGhgaGli4eet282Q3Ips2JRqxoK+///Te4lI39Se9m65CARBMu9VOR0ZGtvYP941s3Lhx2Eb1RQP9A8eVnRqKiilCnW4EbgLnxwHGWjMxMbGlPd58dOG82bt7GZ0979EAesO3v903NDQ4lCTJkcHxPAQbRgRvTJGidcULB+KNtVYmJycf2717972L'
'~$b64_logo_mor += 'Fy8eVVVZuXKlrFy5UqUHuAG56qqrOOqoo2b19fVV8jx3IiJWDL7YAxlXCoVbnDq8yzEmYnRk4q4t945s+z8f//1OSCWKrinMQFU5LbbMyj2pcEhSW6JKQ4S+HksE3Qf6e1i4+3RBsk9yw3dSsjLx8UR9UvtHcRp0MOMs48ZGxA+KeeIONHdufK8uzuCMNO1qpT/ZfaQSXAm2ewIwdTfxEefHljm5K3hkByN8JESdjFvO3s4jh6LTuWzqc1+SJEgnxRXmsAeNGFG+20vaORiIdpTTEsNs78imAdqiihPD7Mjw8es+rF8r9lKUu/WuDoItCcXFdHcF5yqcOOc9OYZxhS3AQxcvlxGY6smbFsB1aGdNWozKDk00UjA4UQ98Lexy6ahqqmjDWIOViCSq'
'~$b64_logo_mor += 'Mjw8hLWWeq32M8DyANCEZgRJDtUMtKhIRAJRCpVJiKMgwp4rtFsgg8AcXCcm77QYOGwuw8cew9i69cx+xgXUlxxH3h5DbEWl0WDia6vZecd97K4ljLbDNiRLDO6hzRx93130n3givj2KNXVmn76U7NY7OOzyS0gaFj+yBbWKrdYgb0F7N6SboLMV0r1gJ6EvAg1y4tT6oX8YhufBvMUwvBj6ZgOVQzozScHWrlbD3x1WL0gSVuhtO+6uFhr6m2xE61BZkzes+efqMU89+6lHHLf0lRQdVQbwJeNPCxf1IDulqt26ULR79+6N96y799q5C+duXSpL03IhP1DrwXe/+2U7vnd8LM9du1qxtcCkUokK9dRgYOOniBZeMcZ4RKrVWuOwkZGRfoSJJ1p6'
'~$b64_logo_mor += 'vrPp3v5Zs+YcW6vXjy7qgoEULb0GutpVMEFEI2vN+Pj4jvHJye0LFizYs23btqGhwYHF1Wp1sXfelXR+DQSobmFMnCjWQJG3Gds7+qiSbl8ye/auXrLMPouiiH75M5+JFy5ZcnSlUpnvvXeFOErhylisyvsYE4QXnBwfv6/dbj9y2WWXNUtTy1U9haqC7GNarVZ1/vz5R0RBUEAB8VKmJ323aFO2MADisly3b9z9EzpmlKkWue5ZNnBmHIF7gvrbkw0jZSfGPsxvfRwT8YkksUpxlkMD1pCyLPdkhnee9VrJVg8/3r27XMR9wtmxYe50iCGAj2OiLOfmS18vm1asULNzZ7FQKxcYE0rz05AzwxjwytWySvzqkw/gLv5E5M3l4lavVqs7uTCfjrLM'
'~$b64_logo_mor += 'FFuzHRWuyGsPIs9VgqiFJUkEbTdNYo8EJbs44goRrvCeYPw2dT0fv0DI1Hag20Jgij2o0lFl83Uf1K8Zz/svWC4PlC0jBwW4nX79xJAeRZPRsA6IxiJmm03kVlpoww6NT/rdHe1KHXniOOLjH/13Dj/yO7Ta7a7EVJjQZqpXSEM2QgsFXYNSiw19lYjERmjexo3vxI3uJB5/jHpzjCoxiTFUbUo1zqkmTWK2IMTkWsUSE6WWRU85hvnnnEnWrGCssvjCp7LxjvW68MILJICQV632Y9uWPV9bwx4H2ztCpyNglHG1jKcZu+++jcGlR+HycXzm6D98MXLiMEPnnosb34NIjh8b4eGv3UGWt8kndjMysofJtF1EbgrGkBc9cp1knKz/LmRgBzpwK746'
'~$b64_logo_mor += 'QG4qtDFk3hTy3lMpLkzRp2pMod3pyJ1HfU6jr48771qHiOX02WECxIW9sC+3w76IgjziwGeVuAXpdDX/VFWjD7/9j2cte9Nvvq5ab8x1eZ4hYr0IhRl3SDsXBJ4yWrDWSqfTyX7yk1uviyLTbDRss1zEnyBxwXe/+91obHLMOZd3xFRr6j1WBC+lsWOxvxcp9BUdqqpxHMvQrKH57ZERKwfYXBfpSfn85z8/6+ijjz6jVqsNqGpO6R6jRV9mj5uLtVZLqv7Y2NjDWbu9qVKppM65+bNmz16aVJKiPSAYOJn9V57gzqYiSJambmRszz1RNXl0wemnN58khWr+4z/+Y/jkOXPOrFQqUZ7leUkzLU1eRUIruC+jZCN459m+c+d93vu9T5CiLb+PqtXq'
'~$b64_logo_mor += '4ODQ4NKQjixSn8WF1HKySDcHp2LFtiZaI4/c/9j9C5cc0e5ltq5bh65ephbhfOen3/+2P7v1AOufPH52PEnK66ej1uW1Gkm7zRcvegNf0m1q5El2/V65NLGQT8Mep1DHRzQ0Sl8G5rLluPXv1coO4ezc9Z7iJw8yOim5JbA7D0GeS1atEj18N0ty4aTcdTtLDsrWzHLu2VTIcx0MINZMbXAWHsKWuYzIyBxp7xWUQ7p85YY0lPuN4Zg44g+znN/64Qd0xSV/IB88GMhFAE46u8fYTK5tsYKakCjbcEMrCrqBbUajatx0xqHqVVXFWsvHPvpv5No54CeUUjqoZ4NgCf5sw3GQ2JJCvygrGlUjI1SNoWGFug39bA3j6TOevij0yTkPVYV6B45fv5Hn'
'~$b64_logo_mor += 'HdEP9QU4ccw6+RjcxcfTd9gc1R0PITZB4sMZv/Uutt5+C2N1YW8zCz4SKhgfjEy33fETljz9bCRvw+Qo0UCD/hf8OkYceWsc2xfz2I9u45qPX4/2w4SHzRnscjDhDZkKuXqygmur+hiimygSTXQ8dBQmcmgCrTysUMEaKBT9U4pmj5CF2fcixVXm99U4cTDFxxVibXf5DcWSrVP+ajY3tjYOk12W0cEK1f/65ufUr3j13//G0Jw5z3bO54jYMvrwLmxYnDoQ0dCTp93F+tZbbrlzw4YNmxcvPsJM7M0XXnfddWm9Xs+yLPO1Ws0H6vmEiEjsva82m83Dd+/cWW+3O2l/f/8+7pGqXiiURoLTt+spcUGSVA7rmzs44L2PRSQ7wOJeBRYODQ09tbc9'
'~$b64_logo_mor += 'YL8mYO3eZq7o1VRl986dd6lzD1WrVfXeL5o1a/apxhhcwB8pItZ9i8oS+NnGWNPqNLfv3r3r1gX9szaXYLtfelJERO+4445aX1/fEUODQ6dM1fIKlS5s8FHUKWqcBGy2ExMTnd27dz982NLD0l4A6nl+RITvfe971YULFy6uVmtHF/2JRhDx3mO09FfVbh5IgwEeE2PtR+67ZfOWl7/y8mzVmoIdXiweP3yvnqTK2WmOn2Z7wP/oeALfNxdZ4jTlsczwx0homzkgh6LwbWvnnJu76a3DqkSdlAw3JfsliF5n9URVTi6o9AcN4CKLzR2PxDl3F3WmaZ3dlScjq0Id8Hxrme09bYKL1xNG2AIaW0hzbl5eyHNNl61JKcl16LV9Mw0kk15g7L2pe60C'
'~$b64_logo_mor += 'vCcrbIdmNap84PoPan7hG+SjT/Y5QpuAZDv26BYv3UKLQUnvhzUOVphhtjbHzNY9wBJfvAnnHX0DDdRXS5rDlMVLQbMrRYPVO/I8w7s8eLAZwVtheKgfD3TyoJof46mIL6xwFDGQi6VpIDfBSie4BHjsADy2q8Wuu+5kwZmGfDwjqtRZ+OvPQDp70HQvXiw2EbZ+/ip2TTj29kW08cE1U8F6j42EbY9spL3lXuLhIUg7GBHMcAM/8khYxCbG2bD2J6RDhk4CIw7yRDAObC5kXhAxREJIr1KQRYxFjQ3RqIOqV7bvHafls64parXeoNboo53lZM6TutCG4Hywj6okEU2NOW6gw+ENIfOWClM5H+0pVAT/H5o5jE13At761Y/WTrv85actPPrYP7HW'
'~$b64_logo_mor += 'Gu+DR4DSzVHie9mdoiFgtVbGxsbchg0bRgYGBmapOu/EXTAxMXFKuz3ZAptPTEw4gDzPrbW2mmXZYJrmlUb/4IIoslEpR5aXjdcm5F1dQVQqIw26rQL1xVFUr7Of6HK5uG/YsCG21s4b6B84EgWrKq4wGjVThtfFztCQq0dETKvZnNi5c+d9QwMDY9u3bx9s1BoL+/v7jyh4U9LT1f14DoWqRwzNdvPB0d17H7ziFc8f2789oneMjGzunzNn1pG1eu0w51xg0BiDcYF0VBJrjJig+uk9URzL5OTkzr17925devzS1oHqe+XYtm1b/SmnP+X4alKZ5ZxTmVIUwxVUWylVaAJbUwH2jozftXXjjl3HPee4bP9FNEq4OI4YaKfT6rH65YFaD7gZQ4zQ'
'~$b64_logo_mor += 'yRyvvPwP5BF9gp1+CeITTY61FU7K8xAJHUQZpTQKfUhqBTBNrcrnJRGNNC8Ap1y4DwA6KvjYgnPccd4fytiKQ3HTXta147kkLrIs02FKF4+7qTf9OM1oqv3zuXBPet3kyYJ3mcK8rJMRe2XlD9+rX7xkuewM1sKPv+cigGY+OhmbRmYLr2Ajghp7Mw7O5Gv2Vm7L5vrDHzNR6APwqurx4tIcLfgoQVrLTDHVfPAxU/GkaYezzzyTF/3Gb5BlKZU4hlaLz33iozQnJvAS1B6caGiaVnBe6RTchuCzFhqdGxYkMtSNpyPCpns3suDEIVSbmKwCcRWa46ESHVVo37OLR67/MXtiYTT1TKqhoyVnQkmtYefeDrvvu4/DzlyKa46Hz5Ln5LkjSjybrr2H'
'~$b64_logo_mor += 'hzY1magJu1Jl1BmaGsSPm15ouYJ6LkKuxdconhw1DsTigck05/m/9XIWLVlCq5NRrVb5ya238Y2vfg0bxaR5Xhic+q4QsHeezHlOGHJENidPtbvoS88UUCBCxQnbXdvtmM5uUFWT/3z764af96YVb6j39R+R53kuIqZLh3dBnKr0n0bCdaHod2w0GmbZsmUXetUzizKPqnNgjIZioClraiqBiKHee6IoSmqV2qDz3u8zqadc0oP7I77LdlSUKIrmzhnun3vTxEQVSPcvyO/c+XB11tDQwkZfY5ZX78OOq5iXTNkQSbeoI95aG7UmJx8bGd2z8eSTTxt79IFHj5yzcM7ieqPe13UsL2XZHg+q3R/t3jPyQKY6RgjGD5xWUjW7P//5+vHHH72kklSG'
'~$b64_logo_mor += 'FXXW2GDEUNTguwolpah9oZIyOrp3i/d+97x4XnrglFlgkP7bv/3bQP/g4KnGGuNz7wIxs0h/l9Y+PQVJBZvnjp2P7r6zpgMTYqSbw1zTZbpyeQy/PLn4Q4sYsjii4pXxLOcVl/6BfGf1arVPlJrsgnjMRUnEQJrTVj1otKJxUEX5ycWFggZlxUC4rBAvkmkhTli1r4fp2+MUAt/+2+/a2kA5v7isRg6SUgVsO6fl4UYADsHVQYVH/bQULn/B8X3hFOY9WRKzsOPd04GrWI1h+eNrl1HIQOZ7a4xPRCRDQWSLNmpuB2jRksJc6JGQ3hBV7wtthCLN7AO7zJcJeilzLoKRCNU2w8OzeNuf//k+L/7973+PzT++mVqjHkyCivRUWuj8RcVVEx/ku2Lp'
'~$b64_logo_mor += '1oyJDQxGhnsfaXL6Yw8g/ZNoPoAktSCzr4ptDLHluvVsHGmzo88ymkNHhQwp7HlCzNpxsPneRzjs2ARtdYqaRw4+w402ufP6x9hjhV3esCeHcWdoqWgmIh2FXAxOJchJFNqV5fe5U7w60jwnqtb5s79ayaLDF3fPwV/+5V8x3m7SV+8rfN+6Lb7FQiqoV54ymIPzSOrJI3qUrLoT2FsDucqjsz66d7Tsa3sy1uSXVv5u/dKXvvnKobnzXuSDx5vt3WqKllFbMXPL5nSdYhFWG7WqUalRpOV6GXHsAwpGjQmsae+9Og3O8H5KkbGIX0LE6PHdOm5gp3qN43io0Ricu3XrVnMAsDaf/vSnk7Oe+tRja7WaeO9zwJbyX730vLKK731QZRkZHb2n3c52'
'~$b64_logo_mor += 'GWOy0eZo44Q5JxwTRRF5nu/j0SeFG2vpqaYiWGslTVO/a+euBwYHBycLht4T1t/+q90emDVr6DgbWZs75733YjBT2pYhb1neXGAC23Zkz55NSZKMHX744en+EWJBLuGRRx6Ja7Xa3EajdsLUBqj4/GUDk5mqoapXrLVmcrS556EN2x44/fwj26X0rqIiy8V9932jswXOPgR7nP9pQCu5SGrA1KpU2ikPeMcrL3mjXHf1Co0uXy5PqNLRXeSFyw7p0wnYolF67WWYyy+X/Mb36kCmnJWF0ouZTv2t1SYTiubz6QJOsf+sDSw4RXOOc0o+XbWU1HH//REPCNOzx+m+p4wbU6VNkPxV/WntcaS7I/+Z55I1qDX2qcBVT8Q3MADb2bC1yfhjERUrGltL'
'~$b64_logo_mor += 'tCtOzGaAe5hbypLcq96h3kmXAqNooU9SAJTpWnyoeowxWGtJ4hrr7rmHrVu3kjvH5MQk4Dn25FMYyXIyhByDF1uIjhna3tDC0HJCWw0dteFnXpj0hp2pYUcurNtl2PjgKLGM4DtjaHsvtHeh+V78+FY23b6eiRhGHUx6w4QXJtXopDfapvDTioUdG0dwux6C9sP48Udw448QZY+w6Y6NPLDN0UosE94wiaEpRlsITW+0pVbbKnSAFCFVoYMEIFUh94aOF3Y1Oyw4/EiGhgbptNu02i2cc9x0403EEiESbFKQALpSKMN0nKPfdLhkvuKz0hKlJyUhPctO2A4+CsqaZU844QXQdWvW1A87+9knzVuy9E+MMZWpp5J9qHOlcn7QnCzV56de03gUEeed'
'~$b64_logo_mor += '995559U7VXXqnXM+/FS95upz55yG71Ev1hbGnoaoW7Gl64EnPfBcFL58FEWN/oGBhVmWNXpZisViH0mezxkeHjop5Ou9+LKtQdhH2dUXavxijKRpmm7fuv3Ovr6+vd77OEmS+cPDw0tKcoRq6JQLlsumK0tfKM8oYFut1s6dO7c9cPjQ0AQ83u2grCGuW7euNjg4uKjRaCzt3nyF9J3rNndPFS5Kx4+JifHOyMjII8PDw+MrV658vFqID5zLu+66q2/u3LlH12v1Iwsz2ak+5V5XA1UsFlAvAhPjkw9tuGvTI5dc/oK0O0UKZf2arZ0kwhHqyUUOmSPgy0N7vu79We9xoJ/pgR/XVZlXkMgSNarECK6V8tFWh4sufqNcp6vVltJeTxSXyCrx3/6k'
'~$b64_logo_mor += 'NhTOzNzUmniQDxZ1OmR5nt0IsH594UIgnG6Eo7zfD3AOvJj7yGJUeGB3xDoAWTlNgCvUPKzj3EoSqAnTABYfx4Byw2tfK5mfhj0OBQiuWKHmojdxJ/DF/jqxKnnwiKf0n9dDjt5+xkiv3GdqoOE/MYN3BSvMo1zTFnH3WCwGaxS21xZtHwkPmVcgbnSHVy17IFQwZb1JjRgM4WoZMUx5E4fRV2+wa+du7rv3PiJri7lvuODiS0iBzGs36kkVOk7oKLRcONpOaftA1mh7YcILY96w1xlGnLDuYYX2XvzEJnR0A350PabzECP33s/ubWO4qtBGmPTChINJVZnwhOfIhRbCrj0dxrbtxOS78ZNbcaM7aO8e4bpbUjZ6YVsmjHmjKUYzhI6GNGVxaNML'
'~$b64_logo_mor += 'TWdo+yC2nKrgxODFIHFMqsq5F15Ivb8fn2fUqjW2btvOhg0PUK/3YWwUvMBKTzCxGANp5nnqcM7SRk6au33qbvuocReN31SSRw+SX1ddv75y38N3Llzy1Iv+rN7oO1ZVU0QsxSJbMu9CkzXd3i9TAoWE7VMw7jb40mQ6cDnFWAQxIiLF/wuDc1WjXo2oGuMdosFTDWvwIj215tJI1HdtiVVVozi2jf7GUVmW1UvQKP+97q7rGsPz5h1TazROLEFxSmxACtuhwo7V50EI2Bjbbre3btu27aE5c+bsfvjhrfXZs2cvrtVqi733KkZCENtjjNqbGC7p+6OjIw9M7B1/dOHSpc0nr7+NzBoeHj45SSpHOOe8obAM8gUVll4XQAGMN8aY0bHxRycnW/cs'
'~$b64_logo_mor += 'XLhw16pVq3yvlmNPBCftdnto/tz5p8dxPCswSHW/xrJSJLpwpCj+ftdje3/y2O3bdh73nC7Dqas4ocQXVmOK4sT0Ac4YImuJyyOyxDYKR9RzxD1HtP9R/F35uCQujoSkXiWuhsXd5567Oyn/LMpFF71eXvtrfyTbdcWTMyYDi6YA8b2cYYQlOk17nDjCeOW+eEF8F8DSpUVvV8Rl1co+RhDdaOtAgBNFIMoNXXucafa/lVGnVy6Zbo1LFZNmgA/9b4fiqr5yZXhWgT8an+T71QpVa0iK+eCLxFVGaOJyBdcuD7z5qaP8efeQ4vGCO1SA6/mQT9oSFa1lbalIdwPCSwxWvGSPfeuBb3V0qjOHWqXv3k5rfCMixwiSCYiK7JNMLm3sQ47GdxdhYw3t'
'~$b64_logo_mor += 'tMO3vvltLn/a5XhVsizn3PMvYP68+bTHxjGVhDxYryiqQQ0knD6JRImNBtk8lUJSOkBxEsFdG5XLHu3QNzwZWhUiMFR55BZlTKFphFbBZOwUqUMByXNB1YRqWUfZ/phjeJ7Ft3MssP6hhFs2eZoJjOdGJwjA2/ZCWwPIZSo9AE233hZOiUFsiMwaScKVz78y1DSKxu1bb/4xmzdvYnBgiDx3QdLMSLcCE6h7Oc9frMRWyXLBdr1TtKsWMGXkLHgnDzzZvFBVvrDy9YOnPu/lvzU4Z/7znXOZBdslkhRik+ILjY+C6qxFh7k1ol4VXEitOZyWC6Y46UaXQZjZ9b45LKbrrukK/X2LUed80Z2iPWhd1LjUYERDLzRQrzcWJ4kMAgnBkEEARtdvH5h/'
'~$b64_logo_mor += '+OEnVqu1ed45L0XCzxfvu4z2bPduUhURJsYmNoyO7N58yWWXTHz/W99aeNRRZyyp1WoV51xujAm5wrImSZA796rhriim/8jukbvbeb5r0aJFrQM16pasyi9+8YsLTlh6wqmVSjLgfYHw7NsXJCIYNXjju5Hg2NjYbU7dAyeffPLoEwCobtiwoeI7fs7w7FmnRXFk8jwvOSVYCU4XYLASwp/Q0iOm3er4bY/svL1/YKgZ6m/FyZ9Kl52rh776qPM8KOF2KXs6fPcr2Se6c8Xb8yhGIem6UYdb3onigtVrsE5E2ApsEdjgPXfUY+4667XSDKClhpXok6vjF4FQAeIm5rJqQtzq0JlGo7TGQTdy7QXLpbV6tdrLLgtTysAlvlcPUvdpWN+XaKJdwsfV'
'~$b64_logo_mor += 've9lOqxnEfH3flz792Sckrnusz+pqr8IcZazNXJBDuxQXB0CiVjlwjfIjm+8V68w8EoHrwBON4Z6bDmwycd+Xfs6tccKm6ApMjNZFqLxwkJApxnFAWx6UoC7jMv8NVxDTvv6CDthtdKHsS2AlayUYhKaR0fv2DtUmX+7YI9RwauqKX3juwpGYdsdKMhS1lQgz3MiG/G9732PiYkJjBgmJyc58qgjuPjSy/jq575IX18/eZ4VtadikQsqD+oE8Rp618SHpS4FUiM4gS0TnnseUs4/TckyIaoqo5uUOx/K2BPDXmdISzBSoe3DbMtV8QUpZNLB+s1wwgkezQ0mjrn5HmiLam6kmxptK2ReaKviNWxDUl/IuWtPtUaCykVsI9qtFqed8RQuuPhiXJYh'
'~$b64_logo_mor += 'JkQSX/nq13A+DwxTlW6DhS8YbrlGzGkoLzwiI/eG0O+8XyVEuhMwytS0XK1xF0zCgVsE9JG1/1GdfepZJy9eetLrozjG5U5ygmq9qoo4N6WHaELiUIrckEhYpYwEV4GiUVjEiBpnirpZsc0Ntp9YU9jFTAFLt97aJcuUKv8mqG10hXRKTScNwAQQJ8lCETPUZRAX5Ir//s//7jt+aNaJSZKY3Lk8RI3F5rm783L44tqUqfRdu3bcY3Oz246OGufN4Jw5c47ryoT1pBpLokpAgNDBG9nINlvN9rYdO+5euHDhZAlkB0oJb9q0qWqtnTUwMHCcMUa8L7YG0rMWdqPjqYJk1um09uzas65Wq+0ImtH6OAk0EdF2u11v/P/tfXmcHVWV//fcW1Vv6zWd'
'~$b64_logo_mor += 'fYcQAlnYAgoIJHEfHfQn2u2CggoSQBS3ERd+djKOI678VEABEVBktHtURtFBUVkjawIBwhIg+9bdSW9vq1d17z2/P+6t169DEjqI28w7+TR0Ov3eq6pX7557zvkuLbkpzY1NVYK7Y9dBVw3JuKpzyYZZSiHzA+W+5x/fvmH+vDmRpf6OKLP/6VoepyMccxDK+iwEPGWwRftY6gsMZTREOoYOfZioFZwsR5Vx4Ak5mFW/B7e+FqZ9HfhOQExYABHstO9tNAW8YAJMd58T6V0Jpv2YgHZ1sWxfB6aVZDBGBw1rScMEg1cZM7a5EDuj0IQoPWGClaS741s83TCOqsSuPbWvVhzVqHhYea5+49s53pgTjnVW4N0RFgCYTTw2ea7AB6IYD5/0Mep5MXmu'
'~$b64_logo_mor += 'fe9ZqtSXCoDvPdHFPxgcxHwV4TCjcSiRbRWy5aCw3eTaVh8RJGtrmMIM5drMPhNyBKQIOIIJS6o5sBZZdoBDiu3H8JkDJriVWMkA0Du77/EZG3JPC8jjSYvyvnKxRPr3TPHbmWtdvRPgNY94VyU1uvuVWCn4nofHnngMDz/0ME477TSo/DA86eF9Z78Pt992O0j60Eq7xRBVWShZBX8yJFuDSkPs+GUWwRgawr2bgROOJJAEvDTh0QcNnsozTIPAkBEoGWGrOEOIbY0I7eZKrCQNM3D3FsKrBjJobiKs3yTx+JZhUJpQhkAIm+RCY2tvxbYJHbnvTVU0wS7Idm3U0EJhsFjA29rbkclkEIYhMrksenbuxG23/RZEhDiOreOBW5JBhEAQBoyHd84y'
'~$b64_logo_mor += 'OHRcBeVEfzLZSNRujQjsSRKK5NM7Z79zPfCdfSIomTm45uPvbX3HJV+5MNvUMlEpVVVjH8FhEAxxIkZc3XkJ65nmnD3tSl81AnBzpBFtW6p6plkZYR5V6VtpfXudNJkqeCOZmLHVYuLqdp8BDSYJIJ1KT/BFMGH16tUNcNDlrVu3BiIt2hJyc/U8jKl6ryUgfAEGSLKGlmEYlvp6e9ePm9gy9OSuXalsLjW+qalpFhz0sNqVdO+tEMadd3WxEpWwsnHHjh3PnHTSScP72XEn73EQBEFrQ1PDdDuhFyNgxhFpTFcB2x6IlFIU8oXde3b3bpnQ0DBwoA/y+i3rm6aNn3ZIOpuZxMy69vCr48Iag1d2FWx/7/DWTet39n3wAx/VuCaBe1qPMVI4SgjM'
'~$b64_logo_mor += 'NGNbRBNZLOgI9y07j7aNefW8ZmQhHguCEJ2g7gWg9qRdtxJMY+dzjaqEHr6ax5djLIzUmJI4C+sK3ieFQyLeCbfxwmJJmKj0i6ugkIAJJKiisPaP27HZoSLHVigvqHabl6UCpKJ4THJgbrxgjzZBjh50YU62fdTVBbHQ6ks+6r7+rOjsZPG6ifhNKsAbwggxyK1JtaoML5zvelpjEISnRjYr+0hwALgd7bL7ue7KVPrg7US54w2MsgCTJ0dVlwINtzPnhyBMo2Foa7fIIDKOXGOcPzuhlhObwN6VinHLLf+FpcuWIpVOQxuDV7/61Vh0zCI8uXYdhBBQzLYHRo6NxbaQICZW1tMRHgjGMMqsQUwIwHi0B9g+RJg+i1Esebj/OY09glCpSBTZglVi'
'~$b64_logo_mor += 'Q6xAiGsw0nZBESxg6MkBg+1DObSND/DrNX3oc8CCvLGzttjYZKYY9nuy/9cMKEefZUeENmx1JotRGa0TJqC9vaocByE83P6HP2LHjm3IZhqhtbJLqLFVEzGgSSIlgPfO0YCQkEIhmYch0bJ0pQ/DOcQKcf/hF19R4XZI6sbeenui+zMdmdec/S+nN42f9H+0UlqQkOx4bckmX5DjpY3qrriE4yohSxoW7IjPzJzQGmqxHFQ18kzmPsIhbdk1J9n5C1ZlD9yheol1UPVJrWenNpp9z2vK5nIT8rt2VVtJmzdvTjc0NMzKNeRmGOPGBQ5ZyM5tHWzpBxoMGM3SkxSG4Zb+Pb07Dps+q7Cht7dx8tSpU3zfn2KMYSktRQM1FevIYkHurIDC8PDjg4OD'
'~$b64_logo_mor += 'O4444ojwQPO3devW+ZMmTZqaTqcnGGN01ayeRq7XiMgnwbBhIQTyhfzmQj6/9YQTTyzs7/mZWXT/+MetbYe3HRkEfoO2iFivCgoCYJyai3WHEFV8685Nu5+vDBWHaudvd7oa0jBemQ4gyhUoHAT/TQD3MDPdeSfk0mX7n6+MzphVMsooIG7SWa+tJMZKhh5LJVSOsFB4mMI8dqHiisIjJ19A25mZ0F2V5zrN8wFtauxx9gOkYCt8BAAPrlxJZkEXy31B3Pd52OuqXf9XG1P1QHxRwGEYIRbCYWTX/TnXj9gaxTKx22hMWAda+hKc2rsBzAfkwg6KXnul3iDEWDW8wYEPimM8nZbYui939lE0gfmYzwAQy8ovKqZ0iYHK1f48aVP2VdZtmJyeeyfD'
'~$b64_logo_mor += 'vJUQx5aRZayZolOFT2ZxMlFDt06LdtcuPNxyyy343Oc+i4mTJqJSqSCTyeCcD52L8z94PnK5LJRxuyuGA1zYNGeH/WDDTLFhCGG1EUO2ws79IePBzRKzjiWsXgs83g+olERRS5QNccUIWzG4yovI4nhj1xINiBAC+NF9eUxfJ3DP1hDkSxgWKAMWEYmEn2UnqrGxyc4wk3YM2qrACGx7rhzGOOusszBz1kxUKhV4nl30/+Pmm5HyM/B935lo2sXYGA1BQLEicNJEhSUTY0Qx4YXv/Qglw845BLSf+uP++Jhrf/T1zORjX71w6twjPiWl9AyzhhCQxir6J6BFbex1YWHdxt3CbgzA0p0/GFBuPRA8gr+sJR8bV7lxja2MqX7uHcwagjTrqo5W9dMq'
'~$b64_logo_mor += 'BIyDtdvWoE6SlPGDoCGdyUwvmHIzgF3MTD/5yU/GzZo1a14Q+OOYjU48sIUQo3hlCTneuNV6cHDw+TCMh4499cjw8evWz5p41FELgyBoMMYo26m1burGVW6Jm7lOpChZY2dPz9MtqdSwG5zvjx5AN910U/rII4+cnwpSKW10XHWhrtEjShKd4ZHquXd372OaaPuB5ntPPPFETgaZmS3NLYsw2nHJHoy0mw2jDQRJNjAgQSI/VNRbntvx6PhxE/Kuu0QE4qWA6exkYYDTnI3LyLR9P7tq570rwwgRwRppdnayWQbig1k8/1pchOrMS+KUwINXsZWQ92KwUGemYukBKyCXrSTV1ckBA0uVthOaF8zg9k50ybhZYFNXF8tDByC4k3kMCcHrWEnRPVfw'
'~$b64_logo_mor += 'Akl4ZaxeXJ7Loo/hxxrrA2FJ6XSQG4TOThYrDkwjYIsDdceZ+FC27/9E2udbIFPfOhgG0z2M45XGC/iD+7rfEkpURLh7f+7soxLcSqw0ANN9ilafJs69H8xTRn4+asNlPPJu0GzeAhgyMGBjd9mCBTj5cLoFzerp2WasAJDNNmHzlu245ZZf4rzl51risFbo6GjHd6+6Gg8/9ADSqayTj+CqmoXb1FrLWdsJBhsgsFA5xPCAQOO/1wuoWwXufkqhXwiQEQhZcMVYpKZiAV3FcBIk2MH7iGIIkARWba3AaI1USoAUwQgiB//npDUZMSiZuRkHMGEnTJ9MYKSUiCoVzJoxGx+/6MOolMtQWiOVasAdf7wTd915NxoacohjZYn1bl5kXa4NdGTwwTka'
'~$b64_logo_mor += 'vmBUYm2XQ3a9j0SH0pqXGxLwYqbt0bgJdwFDQPfoVg8/8URw80++PvV1y7/wqUyuca7ROpZSSmMMzAvmDs71jbk6CxJCyFG8EmBE8nu/u/gx7sYUG3I0k+SgLejEvtcGxm50mIkB4/u+l8tm5/T09o5n5uftAceTJk6YcITn+b7WWpHbFYnkPUlWGrcakGEyxqCvd9d2mUoV1q3r8YNcemZzc/OxicnqyCjYwWUMj5p5kiBZKpUKvb29G8bPmFHelzxXTcJLSSkn53K5Y0AjwNcadf3k4+UGEIKJIEvF4lDPth2rGxsb9+xrvpckvN27d0/JNeXm53K5w40xxljEKmStc7k2brZqwMxGCukV8+UN29bvenTuKYcVk/ZT0rq768rSDCBzXK09CtPo'
'~$b64_logo_mor += '/9cuPMxgKeFpg/UpaeciK1aCV+LvM9o7YLiL5ardeJ1hjDWvyjBCzB7+CACNU+1jJo3HQgALtYLeZ3tyH7M9Yd/u2U5iaqzt1ei3X+McSXxDCDQaRuR6NwesdnwPHCusOn45lfgApPcDtXJf0vs4Rqjm3Vfwu30fi6MYGmOwQWKGF8XQzPhNTZLFfhOcTbYdohvQBHE9gIsWY7G/GqtrRV1tv6bc/FuRHn4C5C2EUTGBpOaRgbyEcAqU7KokR1YmAUkSuXQjrvv+D/He976HUukUtFacSqXwqU9/Cm8/4wz42lQBB0lVkcy3yBEwRhBsdj4njIAUwLNDhMfuMMikBHzPSmhpV3nZ5OTaVQ7foIkgLYCCPQhiNpCehPQlQmWsdQkLKAYiJooNs2JG'
'~$b64_logo_mor += '7GZu2rXRDCXVQbILFwj8AMVCAZde+nlMnT0Lw4ND8DwBoxW++tWvolguIAh8wOHbEjV5nwjFCnBUm8HbpytEkaveeDRSvWYMZ6QPz5D/h6bPP99X2560+wSmX614T9Mr33rB21onTT9daxMTQ2qlkxFw1TbFbvat7iRZmxoGSGzatPneYn64V1gOSAwiI4gMsWRDblG3ElskrXu1m58KdqUn246hAQxIGZMZHh5umTJ58oJp06dPZGbDDlaS3G3SlkSUmPRYyyW76ck1NEw2JmoDIB999NEMmWBic3PzHHaVjxBWQ9NBLUYcBOzzsBAQpVKp3Nfbv6O5uTm/adOmlqZc0+xcNjvHGGMn8Mm9xxpCjbDmiW1rWJBAqVjc3tfXt/W4444rj7QZXzh/'
'~$b64_logo_mor += 'u/POO73W1taZ2XT20ES9n90myCZ0u/WXJKCdSoUQgvL5woZtO3c+u7/nTxagW2+9tXXSpMnzglTQwsxaAAQSVQRpsknUBEhBUMpei/6+gbW7dg5v//SFS6NqBbXCOkFIkzmWPEx6AafrwG0jhBWsPn45lbraWVI36b/H5JZIYt23hw81BseO0ePOundrPKfi3keBEfdu4eGEtI8grIxNyowAEcYwDJx775W8iQmPAoh9glIWWysFQ2iGEB4EaZBrrBwKwvmewEnO8UDuGzI5agNC2mr6/OFgr1MyG7z3WzyHAzRo5TzzBEha4IgkYcHiSoOEB8EK0lhqMRkke1MreMUCLGWCPLSjS0M4lQgfd1Qj3t/5JJspBkzgwYs0HtdZPPBihHVvJNl2GwCo'
'~$b64_logo_mor += 'mIGfp7y2t6RScyegvHrHXhW63Ib7y9PNwhsFya8zKx5RthA1vsRWeYRrgCdW7Z6Qy+aw+uE1+MF1P8JFH12OSjlEXInx1recjrec/n/wy1/9HC0N45xQ7ggO3tQQVtXI8ILZAMpKCkIAkGkgZKCsBAwl8BSLttRuGU3WOs1UFZ6zTbZET5KhSUIbiybUbNVONFtelHYDCq5ODUZMq8CA9CSGhoexdNkSnP3+s6CUQpBOIZ1O479u+SV++7vfIhWkrY8ejbT4iODczxmfWxihKQDKsbHgklFAkFEzCsEsYLzUz/emhBDAT3SvyLXNO+GoKfOOukhIX7BRzAnfjSS00TDCWNFnoNqOY2YjpZRbNm1Zfeutt3w7l84NqnI51EDF8zwdI4bQgqSUHMcl'
'~$b64_logo_mor += 'xPAhhGBpDBORMcawJzUrkSbfZ+EjQMQsPMCXUjZv2bp19itPPvl9M2bOnKSUgud51i/Q3eeGk3YdO3gnJQwGpDKZVmY5fs2aNW29W7YELW0t03ONjZOMYUNE5MC31URi6WyOA8cKnvQon8/vGhwe3DFz5ly9a+tzk2bOmTsrSKVamFkbSizo2W3WaFT3MVFyGRocXB+GYe/RRx9dqZ1V17QPAQB9fX2ZmTNnzsrkMpYe4N46rTUIsLTzGmXZJBnnh/NPFYvF3YsXL97f8zMz+/l8vnn+/AUzPc8jrbUdBlchP3v5khhbx8VRzNs39q7Lev6wWCSqsmd3upGdIZya8UCVuGamdICFp8pqSVTx2w+SbPVXjARkoYCTMik0VsamsWnluRQeWHbRpAJ3'
'~$b64_logo_mor += 'srhz5HM218lz8VjNZByWbpwQ+K5mVMBQClU/O2HsyJig7RSACOT7EIaBMdr5JAAjL4zQL1JOFHqMaE1mu8+7+0peIiR+YQx8KUdGxgYQJC1ZyRjn02s7SuRsEkftx0jWYAdRtQmitAeEEZId7ou7nxNM4IMirW9e9gEvfLGK1Bt9PTrF/VjZf6I863c61rMA7AA6CQ5pmVRxfoSbQh8fJ+FNYdaaQJKdkslIf4dH1eZJqtGxQjadwWWXfYVPf8s/YcqkyQgrZRAUvnn5V7Fm9cMY7B9CJpVygsPs2mhVFy4necBO0oAQA0yGSNAoqrCjHZObLdlKEJwQcmy7N5lqU4J2IwssMQwok8glOEaicehQqkFNVlNowpMSiFUEz5f4ymWXwQ8CRFEMz5Mo'
'~$b64_logo_mor += 'FIroXLHSIalENeEm7VhfCAzFhNfPiPH22QZhbPnUI8nNceTYCSELGCHgKSXWD42f+gdgcFR7kpn9H322Y/Ibln/pE9nG5hlaKWtiWp1JjRhWJYlNaAHFij3Po6HBgdJDD6zqmj17xvrjjjvxWb15M88YP948u5+bae7cuYx164AFC4B1rim/YAGeffZZAgDf9wkA8vl8c5BKtTHzniiKOKlkHHjDiTvXgELcQRpjSAiBTCbdJIla8/l8267BwdxRM2fOTgVBMxvWDBYJLVOQVee3qEU9krMA7O7fvcmYeHDChKbCxo1q5qRJE2b7vi+UUhZba5xJm3M2ECC2mwDjWusavb27n8rlcsMWmLhvJBwz0ze/+c3guOOOOyQIAqGVUiSIEudysNVfFXLE'
'~$b64_logo_mor += '/QCAjFWsBwYGHm1sbByCA7Duix7wwAMPZDwv1dzU2DDT3SdU/cC537bX0X3+jIaQQhbzpT1bn9mxYebcaWEtHWIpYLo6ORACJyljvYndpID2l+SEfcu8coS8NHYhXbHu781z4IWdM2Kctj8Bx9rz3WsGdK8DT4qlif4kY9JYaQZ79a6Vsc0uQWTNIon2QtiMIG50FNs574GSW+1xM2CyKchiiNtOOZd2JElrLG1JrACeuIIbBoHLpUCrsUa3soqFZnCtLU7yN1ePaOYXuHjUnhK5ZMeVyDlUvJjUmN1MaSngF8voDVjeCDC9WMLea6i6kgHQMPX/MkP+eLffYYwQSxholxvR3TOdjroWUCsYFAsIac3mnUFWUj44udzEX4PZwGhGyk9h+86t+MKl'
'~$b64_logo_mor += 'nbjxpuuhTIywEmPOnDm45trv4cx3vQ9eEFj2n9YAjK2e3Mc32dIkA39hBdKc9kzCYRq59JzMy3jE2dm4xEc8Yu4jk3ZoVReInAAuVan47Cx2kl1I9WSr7UNGuVjA17/6DSw+YTEqlRCAgOcFuOqqb2Ht2jVoyDUhVmoETu8acQoSKWHQeZSCJyWUI4SjZvRS6xfPDCYP0PC6J618qlDTniRmRnfHxNQrLr7p9HHTZr1Jax1Lz7NqkFonTX8ne8kgTRBSsDEGxDBsjLf2kTW35geGVh113GuenjZtWuXlWmCYubJx/fot5XJ5W6VSibPZrGe0GdH5T1CUzNWpswMskdaas5lsk58KJhcKhWOIiMe1jpsHIA2CqtLkmRJoSlW82cHlKaxUuK+nZ3M6'
'~$b64_logo_mor += 'HfQODAyQL8SE5ubmQ1E74xYYjQGxFyWxl5GDQ4P57Tu3b5g2bVplP/w3wBGws9ns+Obm1iNqhwgjc74RtDE5FraQQkTlaFdfz86npqamFugAzmK9vb3BuHGtk3INucnaDi+p9kah6myBq4wHQULkh4sbtm3q3XLiKacMY4RKQERk7v4uH8aMRUpBWxvzF52JmMCHV4nx6Ekfxgb+sH2ev9cE19FB+o7OjWkAJ8R6NIhm7yRRs/B5YYSKAB4CgL4FYLSDsRIAH1gu6kCtyr06z6NskEb17Hi0mPK+jrE2EbummahEiI3BFQ45OrYNQDdEx0rSd1/JF2dTOLZcQUhkEfdVXBuNOjba69Z+sROnmkRJjLGKTINTPkRR42uvvIh2dXWx3NudfR+I3hdU'
'~$b64_logo_mor += 'tfxkeOuW1fEvHtkboutOnwGQ72e+R8bb5sHzPfKMBx+SfUgTwIMHwQKCJQQk7LURVrjBACrWaMtMxM0//il+1vULZHM5kJAIwxD/9KZ/wqWdn8Oe3XsgPR9crZQY2iSaL2STDyezNeuvFjEQMVviNYCYGbEhUsalXxIOAWnJ2RXNsAAUi6xUEIgMEBmbzGqfP0mQxrU4DewCbOdw9s6Sno9icRjLzzsfn/zkJ1AuF8EMpFIB1qx5BJd9+WtoamgFkXXcE0RVoVxBhEJocMFhIU6eJBBGGp7ce+7iNgr2cUwEGWtZiHLjbgS4ltzNd96wIjXutAsPn7HohAs9P3DliKFkuZMJsGPEpJaNdgAEz/M2btx4/7q1j9ww7+hDnjr88MMr+1nAX0pyIyLi'
'~$b64_logo_mor += 'dGPjjlIp3BDHcUEIh4klgpSAgGBUydbWdokcXJ+IjOd5mUwqPadYLM5Op9NHN7c0L3TPLpLFyjioGrn3SJDt2nmeJ8ql0p6B3t3PZbPNvdu3b29rHTfukHQ6PdOMShA2UQq3ASGmUYtQfji/cXBwcPv48eML+5m/EQA899xzqelTph+aTgcLk/mb3URxlYeeVFDCiCrirpjPb9i4YcO2w155WGXfrRrbud21cVe6rW38/HQ63WA53TyiH2GYEsI67+Ug17tz99rBgULv6993dLn6Oe9Got1wSspDExEUxrAAMeDuVfyBiIxzyP67DKf8DzF+6nwG5ilt5WgPlDhAYF9CMOPZaTlrFNreMVI5JHvulwT/5ETR0ZqY1P59f8niQFZBxBbMzQydSUNq'
'~$b64_logo_mor += 'jeuWfoTu4zFa8XR2sujoIH3/d3m+JPxLFEMRwas9puSreqz7OL4DVfxjPZe9rpNKBwiKIe5TWVzBnSzGQo4XB66g9z1sBdrFxuIDPQTvXyWlhGBpJHss4bGEhIRntSlh/1ZNduQ7aV2bJDJeDp/6+Kex8fmNyKTTIBDK5RJ94pOfwHkXfgi7dvdACILRI9DsJKmoKuRfQBPBQNjvYXUNNax1TczsRNIIikH2/1RVNVHs+GwMRIYdcRtQjgJQdQlwLVFjR4kWMZq0+qwFDPL5fnS0vwvfueLbqER23fA8D/39Azj33OUoFAsQUjo4vEgKdQgYlCONuc0xLj1KI47cDJOr/VMrU0cjxZxhNtKH0ML7WfPXdjzLnRC00rVMHn7Y71915/ijT3/3p7JN'
'~$b64_logo_mor += 'rYepWCkAwmi7iJpEQNkaX7IkmUxZWAjhFQr5nWvuv/9rUye1rj355Df276/99pJ2rS4RNDc374micEclrPRTDWeteksKvLDP7SrewPel5/nTh4aGZmdzucW5XG4qs2NP1ggBmtqKVwDGvgDlh/PPDRaLz8+ZM2eoXChPHT9x4vxUKtXEzNpKZXC1ChxJaRb5kgjLDg8OPsVx3HP00UmC2Pf8rWdDT3bilIkL0qn0JK21YYtwTHQ0Rz5U2noiGjekGBoaeqpv587dc+fOjff1/MlMvMSqpbW1eSHZBE4jWrAjM2GqIuKlhfKXw3DT+u2PNDWPGyAikyTFmpHZaXRwKUqWIzAB9+DvPRYkhg3BqzIBUmCoF1tsmcG+DxaE+w75ANm5D4i7O6rr5zCN'
'~$b64_logo_mor += 'UTw4Wfxf8DXWKobGRLjXvoegXMHGgHGpaznyWJ59wZOgri6WscblQYBmY3l9dDDnM5Z/G/N6YYfgWlipsTwjOn/ZB+iAnNOxJLgXeWC3ASAmxHSDYHm3R+lAUqA98iHIZ8E+BPsuwXkQrqIbOUvrExn4Pjbv2ILzP/RhRFEEIewcrxKF9K0rLse553wQe4Z6AUnOGsZtGhykXDu/8KTSGklaBGUslL+qOuL+XZMkQ5IgBKQnASFIGSblFEpiM/KlnLzUiFYLRo6DRxZcz/MwNNyP009/K2648QcOHUcAC3jCw4UXXoRHHnkIuUzGynKBqws6O8kvhsY3j4sxzmerVVnj7lfbCRXkbFUIItIyLPvN3wS4yj1hZrrp0ndljv7Q5/+5Zeoh71BKKYCF'
'~$b64_logo_mor += 'MQ4wYZK2nYR0CErAGtMaNtBa89NPrrt2586dj7z13efstPcRvezzlKlTp8alUqk/Vqq39p4z2sBAvwA4zQnvjxlCCspkM02D/XtyE9rapgRB4LkqtNpzoERJxVTnd1aEgBkDA/3PeJ7XE4ZhQB6NnzJpymGWM1dNqSAQPEqk0tkOxzUzA1LFcbmnp+/pbFNqmIjM/tqTzCwH48Hmtra2RZ7vVbny1TZszZtrFXwYBCKtNe/u370mJMq7Vt++5L/wq1/9Khg/vmlCY65hjuv8kIBzpRCgqjWO+6O0gvQkFYZL25565LnnZsydOFTblu3ogLnnKm4l4IQ4dqp7L1aZWHqANAa7dIzH965u/u4AJuuqH6XT+CAShzEgbUYn8ES7gYEHnavXS09O9OLH'
'~$b64_logo_mor += 'MNbkJgR8ZkRa44JXfoT2jPUz3NUF0dFNetpunJ1O4fWV/aBC/5yE9RJCSQlfSCjNOOe0D6ceYx67MexLbSUw0InVWB2nOPNxD+miRCA8BOzBVmk2qUmrzsEWsScgQBA22cHqDrZkx+F3d/wWH73wY/CDwClgSOhY07Xfvwof/OC5GCr0Q0jhNBwFMQliJmIWVZFjxQxlLJgkaS9qEJQBKoZRNoxSrNA7PIDd+QH05wdpYHiIyuUQIMuPU8Z9sW1v6mrySaaproPgEhPBQr3zhSG87W1n4Cc/vRlBENi2HwGZbAaXfuEL+OlPb0ZDrhGVqAJjtLOesfebT4QwAi463OCfp2iUIobwXLNCjjQBSIIp4S0ztCchIyNvGvft3se4E6LDgUue/fZHgwmv'
'~$b64_logo_mor += 'e+Mh04484QLPD2zfPMG417RTk3dfS2PNMJm153myZ9eu3636wx23nrxsWY/7ULzcyY0BYMaMGeHw8HBfsVjajhpxfmMYRte07VxFUq3y3GrQ0NCY1lqLyZMnN1dXCBrd+bEYEav5L4RgEIkoioq79+zZ2NraumcwDBEEQXNDo5PPEpToW4IEsSFLdhckGLDHJoUUpVJp57Yd2za2tk4eOtCJ3nfffUE2m21K7HeqE3YChJRVFeukVocBSylFKSz1btq05Yk3vvGNlQNtODdu3OjNnj17VjaXmaSV5dckTWjp7s1aOyWXprG7p3/j5id39px4yEj7s7OThRtHzGM21vKFRnnq7nft9z2ACGtPu5j6OjtZEOjvEmDCTvHi4au5GYRjxuhxxyQsEpF8'
'~$b64_logo_mor += 'qz9ZBdC4Fpnx0FUK0edLBHwATttYRYRfYhgQVOAjIEI+VurMJR+h37o51ZiAJe3tMKuu4FkMfEkp6L3zw18xqblPA3Q6hRQR+mONM069kLrHej4vJcFRJzprfn+lAdrl0/E9a3wO/i2grAf2tDASgiXXzt+q1jqueiOX6AgSMMC43CRcfd216Pz8SkqlUlUlhzhSuO66a/HJT34aQ4VhxEpDeL6bgREMWaYdk53HJWZRKqm+3Gwt1oxKHAOC8M//9Ga844x2vP2Md+Bd734XXnHiidDaWIE4WL5e0gpPwCaK2T0/V0WkSRC00SgUh3HeuefhP/7jZgS+D60VtFZIpdL4zneuwpe+9EXksjkYzW6n7pIjA74g5LWHkyZq/PvRGlHM1qwoqRQT44DE'
'~$b64_logo_mor += 'ZMAVI4IgIiX7pMh9kWsxJ8zi11/4TuaEMy78YJBrWqS1Di3twInAGObky8Cw0VYV3xijPM/zC4X8lrtuv/3bh86atfH4448v8V9eVGKoVCpscaAYY+lnbOyxGmZj2LGn2ZGrk4Rr0pm0TGXSXtv48VlYSqOp0U2xFDZOLjezVtpIKVEJw549e3o3zWht3blz48amcePGTUilU23GmFhKa0DgPkAMgDXsMbjn1ADM4NDAxt27d285/PDDB/bTKiEAWLNmjZw5c+bEbDY7VWttBElbWzpGIDMbw1YbxlWCGoAZGhh67qlHntq6dOlSvf/1iGnTpk3e5MlT5wapjGQDpY2GMVbL1smsJudiwDAEMlob9G7ve3xwe6l/0bsWJe7gvDRZC4w+2vOE77r7'
'~$b64_logo_mor += 'XFMAvuAPWbyVJgKM0fcAY3el/puEs8cJGXMJmGZ0jT3Q3udmJW8NMVTKAxNh1anLaQvziCyUU2sRS5bTTjb4KBFMykfgGj+6xgOv2hugZI+5n+tZ+7t7f7nrnexhkkmDhjUz9dIBUkZjTaTx2tMu8v+Tu1h2jJHUvWKFrfJY4F99D5O1QW1r/ID3QXK99rpuY/va63zgqMopH14qgF+JcHsYYslpF9KtXQdxPvtBUR44ya/ESu5EpxhROOnWQLtcEOFrT/i7F3tIvSMGKgTtCTenIoekNInMNBkn2mRQlW3TwMTcVFz2799AtqERl3z2E4iiiAFGXKng61//Co475hh8+lOfwa6eXWhtbnY6ge6+sLbQDlhgb73qvxrLMlRaIZvL4sqrrsTM2bOq'
'~$b64_logo_mor += 'J/XTn3bhrHefjebmJlthuU+1cGASrrEyYWYIIeBLH8P5ATQ3NePyy7+H5ecvt3wyrWG0QTqTwdVXX4uLP/Yx5LLNTp+zClN3rUZCiQWmpRV+eKJCziOUNVdxuImZtqhVu3Da576PoKDkVxqvGdjC7ZC0EpqIsGLFCpz9q58f3TxtzjlCEDFExjIUX3QfE1TCSvGJx9Z+c+vmzY9dsmJFP84880CO4C8L0OT666/vX//UU3fPmTPnnS0tLdPdoOjAOzKnWdbQkMseeuic5sbGxuban+/vVI0xEgDy+aG1e/YMPvOKw0+KBwefkCcsXjwnnU6nq8OkA7++BIDBwcFHmCvba+ZjL9z1E+G2224zl3/j8kPT6fTUfW0oheft8/nzQ/mHH1j7wCAOUA3c'
'~$b64_logo_mor += 'eSdkU1OTN75t3NFCgEQgg31dvOp1sf8kS8VytGtz/8MTZzQO8boqNIL7FiS3mDw58EBawydh1wexrzpn5M7wKhEAyD8AB+FK/TecvzHjxGwKmXLFbhZrtyV7Q7q0hvR9UBg7rwULoKm+LytXkuFOFvQR+sk9V/EQEb7kSRzrSSvtps0L4fL7rRv5hd/SPufYVjJMWv9dhBVwrPCoYvygWMIP3vAvVOw6CMWShD5w7xX8ViFwVqRghEB6TDuVva/ZiMzvPpgO+z6X2vNhAGEFcRTjITCuOOXD+DFA/FKS2xgTnPUHODP7zSk+gmNXli76TRe6ZAc6dDKP6wYwP379chnoQwEcF3NUkQwfkDDQzhvMQEPZ+VlVrSIBDhmwAVpzrbzic/+KOAxx6crP'
'~$b64_logo_mor += 'QWuNOFYwlRDvee+7sfiE43DxRZ/A735/OxozjcikU1BKQbMi511m53hu+85cK4Nk5xzD+WEopVAul9HY2IhSqQhdtc4ZvYVKNubsFCBISITlCFFcxOte93p89SuX4Zhjj0UcRxY0AkI6k8G3vvVtfOITn0Q2nYMgckoVyd3AkMKCYwKtcdOJFRzWSihXjH2DGSANIlnlPFfnNMzQgUAQxuL+geaJV3HnNoGVI/OOFStW8rZ7usNKcfhhFjJnrNmdx0SCDTvrdaupLJy6L4FQDkvPPPPY2pseeODe+8545av6/tIQ76Tief/73z/8pS996aFVq1ZdvHjxse/JZhoOZRjfghdZ2s6io+ALwVrbTYSQQvb37/7jlMlT4nK5NEEpxWzYcxQQK+AmBME6'
'~$b64_logo_mor += 'XbNm1sxGVsJw29rVj3ynubn5mYeefSgvw3CX76fWlsvlI5VSzMweAYKZPQaEc8omIjJEpDzPo4GBgXseX/PojxctWry9Zj62z0U9k8moweHB54eH86uZTTZJYuRuFud2wMYYJoKW0jPDg8N3rV390NUXXnihOtD7sHQpzG23ZSqVsHJXqVSerVQMZvYcINf2Iw3DGCZmIyxRXkRbn99102OPPP/gGZcsLX3ntpXVbVNHB+l7v9LXCML0UojtghAa49T2EiApIEe0uW2zBIAPYEO5bHUOXxYh5L/0/M1gXrmCbcwoGouAFGR3xWxc9WXtFmyrabgINir6I4B9ChVTkuQupP9++Gr+fQV4s4nxWm1wFAETYPXgCYncanV9qe6nkwxQ67BZvbHYqpgk'
'~$b64_logo_mor += '5N2YGBWtUYyB5yCwVhBWZQQePH45xYBFio45udm9GD98NWfLCu/SGk8TQRuDFOwSXUsvHsG9OToxGyTaF4k6ngT2amU6fJyh6lQ8oQkYMohAKEKjxIyNzHhECtzzqgvp0eq+/iDOZyz7iH22jk+fsiJzSP/CHxiFm67U7bd24g5vJZY5BFKnAFaao/3TF0RcvsMgGgdSDCJhoKFd5Wncl2Zlsayk7RWCsQBvYUDE2FPsw1nvex++c+XlyDU2IAxDEAGpVBpRFOH7116Py7/+LWzYtAG5dAbS92CMtgCKhJJWReXZSk6pGA0NDVi16l4cMf9IlMtlZDIZ/OAH1+Occ85FU2MLlIqrjJjk5pLCDu2jOEa5XMCM6bPwuc9/Bueecw6EJFTCEEJISqXT'
'~$b64_logo_mor += 'DACf++zn8OXLvoxMOgchPKeYX0NTtyAJFGLGTa8IceZhjHKk4Ysanh7BWud4dtBHoyYhFEcivSR3bfmhWuSk2z1Rd8f0tB4/f7xsmdZYJBkE2cZAiZSkQJIQAbHnCQoC0lqQFL5iYaJN69f3NjXIgVedfnb5+OOPj/+qcxFm8dWvfjXX09PTMnv27HEAUpLZkynpCSM8mZJCiIBNFJEmbZQChDCqXI77WltbRaVSzAKer5TyjRDkKQURBCSlhGTJRhhWSmljDEeFwsCUWZktHR0XFexQvUtu376uMZVqHodIZGMiP7D6aX4cx1WXHdLaiCBQAVB5/JltPXPeeOrgxW96U2UM50bfXvHtxnRbeioEmmMV++STL6UUUspq5RDHhoNARoii/CP3rdvy'
'~$b64_logo_mor += '5uPfXHjTxW+KXmz61dXF8p57VuTmzJkxMyDTYJg9ra2vBJEmVYEwkSalNLTyjCqWh7c8sXXLG84/ZaCjoyPa+/kevpr9UoiWbBqcB5BNg3UE1jFY+qCKgZAhKPl5JGEaMuDBItSyi6iAf5C45ypuVSVIL2sXZunbdbAhtucUShjsAcotEGkNQXmoUy6h/IuDNF5YZTz6Q87lCwiS1yiGoCYAwwDScjQYR/qgYmh/L5ceee9lCJIBqBSCWnwo04Do6DTCvRd97mKJdje5Ocjo6mLZOjDQ4MWtWvmQaQ0RaAgZgIQHKldAmRhcAKDT4GwE1mlwxoPREViFYC8NigSkDECVQYhsGlwKQQ3JfS5gMhJGZ+y5DQ4C8KEafVSS5PzC6wmDP2OmO6YqNGlL'
'~$b64_logo_mor += 'nouuY9rkuF8NUs/br1ZnPjg6ybVLoFsfJU8/gyn6T02RZmgybEiTdq1JZdMdK5vUSINJ21YlM1jYvwsp0Ffow6knnozv3/A9zJ03F1EUgZkhpYTnedi5cxeu+d61uP6G67F5y0YI+MhmshCSoLSCqYE0CWe6mWvI4E9/+hMOP3xuNcFdfc21OH/5eWjINUNrDSEkhBSQQoKZUSwVoFQFs2bOxvvOeh8uOH85pk6bhqhScQkRyGYb0NPTg+XnXYD/+uUvkEnnqrU7IbGYsVtfKYBCxLjsqAouWWgQRgxPsh2yVa1jkPicMAlKVCm07yMoKfnF3A/0F/ZliZPU/E/89AtBE5rkU6ERwXCGhtJFam7K8dBwmsaPB3YDwG6guSnkKGziaccdFy9cuDD6'
'~$b64_logo_mor += 'mwIAmGV3930BsE0CQBAEiepJ9R5tawOiqJEBoLm5udzX18dBEGST30ulUnahamiwb/4e+7ioMeIoinj+/PmRO88RYCoRnnnmmdTGjRu9oaEhSl63NqIo4ubmZm4cGjIntbdXDqbCJSL8+te/TkkpvXK5LPL5PJVKJUIr0IpWFItFyuVy3NDQwEopdfrpp4cH8/zWlubOVF8fvGB4iPKpPKEfwDgA/fZ3KqG9Zrok9HkrTi//JVCx9RipiLq7bNuzo+Mvq8XZ1c5ywnxQ35Pg9m4L5/tHvnZdXSwnrAMtBYx1PPjzz2fMA+F2dMludOhPyd98MY2Wi7fSE6+/UZ13fxdYdsC+kUuwxLsLd6nF3hmfNKLy9YjD2LASBoY0YjDZRqUhBcO2moMwVk6J'
'~$b64_logo_mor += '2CZBN6OTnsBQfhATJrbhS1/7It571nvcYhODmZFKBQCAHTu24xe33IKbf/wTPLLmUZTDgpul+Ej5KXi+78ycDTLZFFb9aRXmzj0MpWIR2VwO3/3e1bjwgvORSedsv8AYREoBbNDU1Iz5C47EOzva0d7ejmnTpiULHpgZvu9DCIHbbvstPnbxx/HM+qesSomDZyWC0cllFgQUQsZn5kf48tExyhHgeU52a5Q0u5vBycTYmnQgOSgr8WAPz1gye/bmyLobv6ztIAL+Zu2lv+Vr12OvhPnntJ3/p57jSz2/l0sgYd9zr5f3mnPia/bX/vDTy38uB53gAKZOgHZieXqyOHe1FMGU7en733JN4fy7ayu5drTLbnTrxf5bV2iozphDZSwOUZraBAftEluS'
'~$b64_logo_mor += '1LS18nDTOgMDKQXCqIxSXMA73/kO/N+Vn8Ph8+YBAMKwDKUUMukMpOchjmOsWbMGv/nNb3D7736HDRs3Ys/ufjADzU0tltfkC9yz6m7MnTt3JMF992pceOH5SKUyiKIKJk6ciEWLFuLUU07FG974ehx37GL4gQ+lNJSKIYSA53kQQmDz5s247LKv4PrrbgARIZPJIIpjSwVwYsFuiAOAUawwPrMgxpcXxagop1MjrZhfLTG3St+SdhfjCSYDyhdFdsm464qP7d2afBne37+nxelgj5kO6jP8570u/4XPi/+K160e9fgfHwe1u+gEi5Ug80n5q6Xj+fDfKy8c3OU/+Y4ri+++c19J7gTv7R+NKfymQiQ0xwpgaUhDkwazgiblcJAahpVrV9pKzrBN'
'~$b64_logo_mor += 'gkIKCEEYLgxh4oQJOPeC9+Oc8z+AyVOm2PZLJQQz4EkJz/cBAKXCMHbu6sGGDRuxYeNG/L/Lv42dO3chm83g7nvuwmGHzUEYhkin07jmmmuxfPl58KSHL3zhCzj7/e/HlCmT4bvnUkohjmz3LpO1OIHBwUFce+21+Na3rsD27dvQ2tQCECGO4ypXK+FteU4lpRwbfP2oCJ9cyAgresTvjhgkRhQ3mC3MwTgUJRG0L0VQUPLMlh/FN++3NVmPetSjHvUYFQdF9F4JMl1g+Q19+p15ue0rWdXcNiGe9/OPp29510osU52O7Nbt6AMPqZ9926eg3UN22KecLxEojwN4xodEAI8DSPgQ7EGQB4JXJYMTJKTwqnqJLU2tKBaKWPGv/4ZTTlqGf/vXL+P5'
'~$b64_logo_mor += '559HKpVGOp0GiFAs5FEYHoT0fMw55FC87vWvx/Lly9HS0oJSsTzKbqZKJBYCggII4WPRokWYOXMGSuUQhXwBpVIJxhhksllkslns2rULV135XSw5bRk+/elL0L+7H60t46wmpdY1RGT7/IEghCxhDOOGV0b45CJGGGnLdSNUCSRMAElidqBSh3eEIKi0j6Cg6Rv15FaPetSjHn/BBAcAHYDpBIvtU+/+4rDc+od03NLabOb8+FPp2z+zEmQA4nZ0SaBbL8ES76HoF7/IcfaffU5v9ZENJAIl4bNkq3Yi2YNHPiR8SHgglk4HRgCGqoTnOLaAjtbGVuzc3oMvdK7Akle9Fueecx5+8+v/xvDQMHINjWhoakEqnYEyBsViEYVCHpVKiFhXEEUV+zy1'
'~$b64_logo_mor += 'JSwRPBnA83yUSkWb0FIBGhobkM1moZTCvatW4eKLP4ZTTl6Cj1x0MZ55ej2am8ZBSoGoElsbHa7RJGeGR4zBCJggY/zy1DLOnqsQVhSkYKeUYWdvQliu+ijfPAaISaV8pEpa/Pdzaf1Z7oTY26m7HvWoRz3qsf/wDv4hxEAn3bh5ZXhJ8xHn+sWGu4OoeVqrnPPlS7w/zV+tbvhINzqGXMtSL8ES7y71H/e+ItW+ROrgWo/811RQ0MysJUMysaUrEdfwPhh7zx2ZLVHaKIN0kEYuk8XwQB7X/eB63HjDDzFv3jwsXbYEy5YtxbGLj8X0adOQy+XcIQOAgTYKSlWNYqoJLlFWaWhshBACvX29ePyJdbjn7rvwh9//EY+ufRRRFCGbakRzczOUUoii'
'~$b64_logo_mor += 'in3sXkiPhBQ7HALLJsW47vgKDmk0KJUBXyYvzTW+T5xYlYASY1eGSgukIi2eGlaZ9x9/QzHmTitDWb9l61GPetRjjNnqpT4wIXt/JvXb1zeqKbeyzmiPsumy6Fu7k9ZdcI068z7Aoi97cSXdhbtUOzqDrf4zl8YIP6sQebEJYxATQwsmBUUxNCloVnZO5+SUDRSYlNM+cT9zMyshbFKoVEJEKoIUEhMmtuHQQw/BvCPmYd6R8/Ddq76HTZs2orGpCX9adS/mL5g/ige3/NyL0NTSiNNOPRnaGKxd+xi2bd8KYywaMuWn4QdBVQjKJEr8iXK7k0PwCCgoRhwbfGxejMsWRUiBUWTAr5mzwQn4EqxVLMSIAoBh0inBQQS5uV/Lf5r6o+ipgwCV1KMe'
'~$b64_logo_mor += '9ahHPf7cBGeTnKUIfCZ164Ut8ZwrlfFLQgRZJYbCYdrx1bsbf/iNB/t/PAwA5+E8/xpcowDwqan3vjrk0mUG6gTFETTHkUEsNMVkSFOM2KqewHLjDGswYmhELslZU1UScFT6EX4cs0FYCRGGIWJYcEhDphHaGKQzPv70p1U44sh5KBeLyORy+N7V1+CC889H27hJKOYLYMPwUwGEsIatWmtoY2zbVCQVmwPpOp6bFFYgZCgEpmZjfG1hhPfMVohjK7YmxGjJr1p7RZJVo3IwoFKSUjFjfcj+W5tujJ7uaofsqM/d6lGPetTjoEP+OQ/uxkruAsuL9bwHj/ffks9w0z/DICQORA7jXz1NHfaWBd6r9LQWWn9z+eYyg+kB9Kf+qL//3FH6tT/UXriF'
'~$b64_logo_mor += 'gZke+dMYJEAUkxU1JyJrKZJoS424WlsWtP1pjeoIG2ijLdgDBtKXyKQyyKYbIIQ9zSDwce65H0Tb+DZoFcPzA9z/wAP479/8GoEXwPc9+IEP4YjZrA2qJiYuuVWbhMI2Nn0BFGNCWRHOPCLCjxeHOHWcRhi747dW4VZ+MTl6x42zCRyJDJdKC0pFoKfLJnhz8w+jZ7kdcmE9udWjHvWox0uKP9t5twOku8DysugN3wz9ngvIKweEWCgTFRvU1AVTzHHfm5V/773Ls98+i0DiNnynAoAacar6U6X72inR5JNT5H00hWBjCtmUT4EvERiPfe2xxzJxJmBpEZckR1qDTniPhLSw/MQMxkHsldGIdQxm7QZYNTM9Gi0Fqo1GJYoQxRGU1mxsTkLi3UWj'
'~$b64_logo_mor += 'XZ3hkW1VDpYYh7dp/OxtMW56RYjpZFCKrF+nRUkSG2NtW0b731rTaquPT3GakIoMniwp/00tP6w8X0dM1qMe9ajHnxfey/EkSZLrqND3OtO/60/xlOsE+w0GUdlXOTGejjxqGOkbL8pefw5RfOVAw92/vqmnowgAt+KaEir4zpuyZ3f3qz3vJoh3E8vFhoSIbZsyYqvrKZgFCZbEwnmmk1X7BNtKiJBYWgkIsi4CVqNS2TajZChtcwY7KS/p5OOtOLPVzmVnnGmNRQXYmCphWxIQG0a+CEzIaVy6ROPDrzBoHjIo7TQgz87iXKHJzIlfslNaFY6tMKKmGqckpyuaHi6A3zb+x5Vt9eRWj3rUox5/JwluVJILqev/pu/uycStPw1MelJMYSgg40Y1'
'~$b64_logo_mor += 'DaTpNCULp40bes3j52WO/4UKdt+SH/q3x7oB/ZvSjbsAXH42zv7u07L31FhGZxHRmwWjVbOEotgaNloPLWvbZWsgWG40ASLhlhkYNi6JWRdrpSPEihBFlZq6LVEZAcCmivRglzyTDCQEwZcCsWbkQ6DBBz50nManT1I4rE1DbQbCIQMvcJ1UIh6lPFP9NvGRYLY+QoRUwOkwplW9Ot0x6yflHfXkVo961KMef2cJLklynbjDWxmedtel/n+9Js2TbvS5eXHIXiUQRrbQhGhIacSgRWkvvSgMg083p76y+v0o3Rl7A3dQw9bHb+y5sRcat0Pj9pMmnTQxLNCySIs3MouTDItDmGRgjYldVSXIJKRpB3Os0gwESTBr6yLuxo1G86gKbmSkJl2CBNgY'
'~$b64_logo_mor += 'MgSWziYnYoFiSMj5Bu+eH+GTxxssPpSBkkH4HEOWGdIDmIgTT052ZjRVSApZ+0PrxAktCYEvgEJE391W4EuO/GU579CS9eRWj3rUox4vQ/xF3HcTCsFHxp3ZNMdbdk0jpr5zV+8iZVA2wtsphtFr8ibPBpBGaE+hhAr2sEJpo5L5dTFKz5CvnpNe5alsU35rU8P28paiatlTwBFFZY6vaHWMEeYwxWKqMiITM5NmRQwNXTWHNag1zwUAwxpz5h6GTCYFBiOdSqGntw9bNm2F53tg4x6rNTQbhJoAIzGpkfHWw4DlR8c4bprNP5UhBvUxRJzY7QLOCDzhAiCxuqkegQEzoNOSUhVGb0nQv4y7yfwQAOpUgHrUox71+AdIcMCIbiVJYNW7XvMvpZ3H'
'~$b64_logo_mor += 'r3z2sTdkNu8+tELYJWN/IyqmyCFHHFMBFS4IjcjTVIFCDJYaIRWgKAw1haUQxbwy0SALXYIwHoRqVawnlLTKlDmSmmJSiKA5HrHTS5wfEy91HaMYFqyLgYvAS6MxlwMRoA2jFDMqZQUgxjETNc48EjjjSINDW62dnwoNzBBAgyNmqInHDUuu/at9+QTGw9BsQCkffqhoVd74H5z402g9t0OiG6ZO4q5HPepRj3+QBGfX9AReQfzgp1tPzgzOujK/45hjHlzzunjbjilcRL+oYABG7iFFw4g5REyRYWGgSSNCJGLEIuYKVUwZESpV21TDGgoVNiIyimJSFEFRBJvklLU1Jli/XjAM27kcyAJPwNYc1ZAPDR+aPOQ84LDGCk6ZHOKNs2KcOhXIZTTA'
'~$b64_logo_mor += 'hAgARQTsYXCJQRI11uzWmhcSTKPcSatwEh0IpGJDpmLw3WI/XzLldhR5CTy6C6p+G9ajHvWoxz9YgkvijiVLvGV33a3e2nxWy2Vn/Pr/tWXis/fsmIs/rXtl5bEdM8XOIkQeRSKUkSWG50cwooIYMSqocAUhYijEHHHMCu4PMTFpjqBIIUIIRRVoimBYWbFi4XzonR5KbAwqSqEcRzbBwaAp5eGYyQFOnS3whpkxjp9aQaZBALGGKTNizRAG4CEBDDPDACSYqur/BJBMMhmPXFUGM2BA5KckKNRYUyFxScvN+vdAvSVZj3rUox7/IxIcAHS1t8uO7m4NpPGzY059x/HzVn9+Zlv/McOFDJ7tnRY91TdTbBmeKPYMzsSewWb0xxEXMIAYedJUBkjD'
'~$b64_logo_mor += 'UASQghEKChEMGSiOoChGhUuIkWigGMuBg4FmhmENIkbWM2hJx5jREGHBeI0TJjFeMUHjiPEMP00ACxhhoG3SgvAAHgL0LgZCsK0GnVCyq93YITdJUDJrYzCMYAS+B4RaDMSMy1fvMpcvuwsF7oT4C5iV1qMe9ahHPf5WCQ6oNuyICAbghttPe8V5C6c/s3xy2/DhSAMQiIu6EXv628SGvkY815PGjkEPu0oCQxWfIi1RqHgoaaBoQpR1hAgVxGRTm+crpAKNlFdBSxChKWPQllGYmlFYOJ4xt01jVhuhNcVIpTRgNFACoorNNtIHRJpgyW4ADwI8ZJg1wJLA2qL/ySVACOd2YM/MQMBIICUFUIlpAISb+2L+1oyf41kAqFMA6lGPetTjf2iCG6nm'
'~$b64_logo_mor += 'IDv+ExoMXIgrGi4442vvm9I2+OG2xnABRAWIoQDrd6oUSBkAkqCkh3LsoVgWVIqBMLZqJQY24TSmgKa0Qc7XyEkNz+agkfDslxLSPoYNWDNExYkfS4A0gDwBBQYzgX0wGzdNVFQFSbJka3UDNoYBAQSeB0SGNmqi60MyPxx3MzYnia0OJKlHPepRj/8FCS55bW6HSCqa89CZ/fxZ339HU3r4QwEqp2SlRkkxs0HkC4YXQApPEIgBzWSnVzUzLwH3H5tGjDZQmqEMbMklABkwZACQJyAJMMbAsBvHFW3FhjKBDINsMmRbpXEVTOKkkQ2BDUC+77EAgLKi55joyj1sfjizG/3VxDYfXJ+11aMe9ajH/64EB5eiCDWJDmDx5DunvnZcdvi9uVT0xoaM'
'~$b64_logo_mor += 'ngACtCYmcGw0gw2T0STAIBIMkpTkMBhnaQM4AIhAVRWLBECSIDyC8WzO4QKg9wA8DEAD5FW96RjOlJQFmAmGLLdN+mRZ4yFzgZkeDJl+XoD5j1GJrQuGqF6x1aMe9ajH/9oEt3eiE93QiX/M2jOnTp+eG3pTJqXeKj19ciBNC2CAmBFr0jBshK3eCEREhkdKpeqcbNSJ2h6jAZsIhGEw5W0FZ6yljaXMWQQkBAEkSHiSvcR3ocIUMfBwzPSr2Jhftf0M66rnUG9F1qMe9ahHPcEd6Ji62iHaR7X2CJs/0HRoUxAuE1K/TsK80mOenQpgDX8YgAG0ZsMCmsmaBZAEpEcwAoBmmBAwwwCGAEQOLOIBRCBjdUiEBxAJVNVIIsMxBLYYQWsUaFUozao7'
'~$b64_logo_mor += 'NB5JPNqSxFxPbPWoRz3qUU9wY6/qGIQOCOyV7O55c1PrrLbiouYMjg2EXkwBzSGDOcJHiydNapQJUASgCKAAoGwTIeASY3L2Aoit+02RGT2GsAma1jP4cSXxyG6Bp+d0Y2jUsdXna/WoRz3qUU9wL0uy64TAk6D9JZWd78VEavQnZ2Q8TUJMMgoZUzBNMo8WitAkPARulhYxUAahRIwCSeSlxK4Ko4cFeisGPZO6UXiR12fUq7V61KMe9ajHy57sLAJTcic8boekv9TzL4HX1Q7J/0AbgXrUox71qIeN/w9/ff+s64gscQAAAABJRU5ErkJggg=='
'~$b64_ico = ''
'~$b64_ico += 'AAABAAYAEBAAAAAAIAAoBAAAZgAAABgYAAAAACAAKAkAAI4EAAAgIAAAAAAgACgQAAC2DQAAMDAAAAAAIAAoJAAA3h0AAEBAAAAAACAAKEAAAAZCAACAgAAAAAAgACgAAQAuggAAKAAAABAAAAAgAAAAAQAgAAAAAAAABAAAxA4AAMQOAAAAAAAAAAAAAAAAAAAAAAAB/wD/AQABAAAASMg4AWXypABx/+IAcP/6AGH/9gBD/NUAKN+KAA+qIQAAAAAAf/8CAAAAAAAAAAAAAAABAAB/AgAAAACKCYOGbBeP+UYidP8kJFX/CjFV/gRVhv4Eetj/BHb//wBK9+sCKtFrAAAAAABVqgMAAAAAqgBVAwEAAQCTAWGigwNX/0oCJvwiAAT6DAAA/Eg4'
'~$b64_ico += 'Nf1nWVT9AgUA+wA1TfoHfOv/AGb//wE33YsAAAAAAFX/AwAAAABUAjdzUgM1/z4FKPckABT8UklP/ZOTk/2Hh4n9k5WX/Y2Kiv1YSkb9AwwW/Ah10/gAcv//AkDhXwAAAABVADMeJQMY8kEEKvwsABb8aGJk/ZeUlv0cGBr8NC81/VhVWf0WFBX9kZGV/XFnZv0EBhT7Bofr/QBq9ukAGJEVWAI4fy0GHf8jBBX6Pzc7/Z6cnf0BAAL9Bg8//QsQOv0KCCb8Cggs/QAAAP2XmZv9SDcz/AUxX/oClf//Ak28cGcBQcAiBhb+AAAA+3Rxc/02Lzv9AAAb/QJkyP0CQZ/9AzCI/QJVuP0BABv9KyQv/Xp1dv0AAAD6BZT1/gFky7dvAEXVIxEb/4OF'
'~$b64_ico += 'hfubmZv9SXWl/RR2zv1Wt//9QoLj/S5t2v1Ut//9EW/K/UJxo/2bmpz9bWll+wF90P8HYsHSkwBfyiYKG/83Nzb7g4GC/TFHc/0ZTqD9K0S0/Y6h6v2uv/j+IDqo/RI/hf0sQGb9hIOG/S8qJ/sCbNL/FTaIzuYAlZpuBEf/BgAA+mlmZ/1XUFn9AAAE/QABNf1hdLz9p7Xm/QADQv0BAAX9QjxD/Xlyb/0AAAf6E07K/icGKKr/AKBB6QKV/4YEVvwgEhj9n6Og/TAsLvwAAAD8Fh9V/Cw6d/0AAAn9ExES/KWlp/0oHRj9ERte+zUUXf8bAABeAAAAAfECm73/ArD/iwBX+RsnHv2mpab9aWZo/U1LUv1iYWr9TUxN/amnqP1OQUb9IgAZ+0gM'
'~$b64_ico += 'Rv4jAA/dABUVDAEAAQDAC4It8Amh+f8BrPyHAFP6EA4O/VhiWv2Jhob9nZiZ/W5qa/03IC79JAAV/D8FK/gzAh3/FQYSVQAAAACqAKoDAAAAALQWgFntG6v//w26/8sBhfk1ACD7HSAd/DE+NP0AAAD8FQAM+jwEKP1pA0T/YgNCjgIAAgCqAFUDAAAAAP8AqgMAAAAAiyFpTc4rouH/HcD//xLA/9EOlP6ICGH9dhBX/4ELXf+VCGX2jQRcfAAAAABVAFUDAAAAAQAAAAAAAAAA/wCqAwAAAAAAAAAYjRhrhboThdTYEZj24xWh+dATluGtD3yiXQ5ENAAAAAB/AH8CAAAAAAAAAAAoAAAAGAAAADAAAAABACAAAAAAAAAJAADEDgAAxA4AAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMCAAAAAAAAAABEry0AZvWHAGv/ygBh/+4BU/X7AT3t9wEu5eAALOCwACnQYwAAjxAAAAAAAAAAAAAA/wIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQBVAwAAAAAAKD0ZEi+rmxtJz/QXWtn/DWPP/wZx0/8Chen9ApL//gCE//8AXf//AUL4/wE45d4AKNRxAAAABAAAAAAAVaoDAAAAAAAAAAAAAAAAAAAAAAAAAAA/AD8EAAAAADEDKUOQCYjmog2Y/3kEVP5SAC36NwAd+yQGFvwNDBb9AiI1/AtegvwHkdX7AYz/+wBk//8BTf7/ATTgxgAcvyQAAAAAAFX/AwAAAAAAAAAAAAAAAFUA'
'~$b64_ico += 'VQMAAAAATwMxTbwBffqYAmL/PQIe+SwDG/0qBx/9GgIS/QAAAP0+Njj9jISB/QAAAPwHAwf8EExk/QaG3/wAff/4AV3//wE95+cAKskwAAAAAAB//wIAAAAAVQAAAwEAAQBIAC4xlgJi9lEENf0YBA/6RgMv/TgDJf0KAAH9Ixkf/VlZWP11c3T9s7S1/UdJSv0tKSv9AAAA/BARF/0MaK39AIf/+QFl//8BQ+3lAC3RHAD//wEAAP8C/wB/AgAAAAlYAjnWOQMl/ywCGvpnAkL9MwEg/QwABf2Hg4P90M/O/aKfnv10cXL9pqWm/Xd1dP3U1NP9lJWW/QsDBf0PAAD9D1ea/QCL//kBbf//AUjsvQAAAAEAf/8CAAAAADUCIXMkBBb/MQMe+WEC'
'~$b64_ico += 'P/0sAxv9EggL/b26uv2urKz9Ih4h/AAAAP1OSk79s7Ky/QAAAP0XExb9npuc/cvLyv0UEhX9EwEG/Qpjsf0Ajv/5AW7//wJB0VkAAAAA5wCLCzoCJN4aBBD+SgEv+y0EHf0IAAH9sKyu/ZyYm/0AAAD8CwYW/BAMIP0YFSb9Ix8s/RAMGvwOCBT9AAAA/YiEhf2+vr/9BQIE/BURIf0Dgub6AIv//gFc3M0AAAADkQBcTToEJP8iAxX8LAYd/QcAAv1bU1f9yMfH/QAAAP0TDR79DhZE/Qcjb/0LDTP9CQoo/AsSRf0PEDT9FA4c/QAAAP27ubr9amlt/QIAAPwPSXv9AJv//QFx6v0AI3Y6igBXjjwDJv8WBA/6FgcQ/QMBAvzHxcX9VFBX/QIB'
'~$b64_ico += 'DP0UDi39AjKN/QB58P0GFmX9CxRT/QBczv0DJX79Ew4o/QUDDfw/O0L90dHS/QkGB/wNFyT9AZX0+gGJ/v8COo1+jQBasj4DJ/8KBQf6BQAB/QsGCP2KiYz9FRQt/QkOPf0AC2j9CWjT/SnI//0GOq79AB+V/R+7//0MbdX9AAlk/QsPPf0KCSP9h4eL/RYSFP0BAAD8BILJ+gGV//8EPoeomQJjvTwBJf8bGxr6ycfI/c7Pz/28ubr9nLnY/QWP6P0ys/b9b8T9/WGj+f1bj+b9I1bW/W+5+v1it/39NbP3/QGJ5/2Ut9r9vLi4/dDR0f2Rh4P9AWWi+wSW//8NLWq7tAF2sU4BMv8PDAz6QD0+/UpHSPyFg4j9O0ht/QU/lv0mX8X9UXLX/SZJ'
'~$b64_ico += '0f2+zPr9nbX5/WiC4P0ZMLD9JlSk/Qk7gv00QGH9goGF/VBPUf0tJyb9AmSw+wV8+v8dDDa13gGRjIYBV/8LAwb6IQAR/QAAAPzAv8D+JyY3/QYBJP0HDUn9AhJY/QAXiP2uvfD++/z//iA/rf0ACk79Cgo4/QsDHv0UDx79w8PE/gkFB/0AAAD9AGre+hNJv/8lAAab2gCOTeYBlP8xAx78WQk8/QcBAvyHh4b9k5KV/QAAAPwYFCT9FxMm/QAHTf1iecr93eX//gATcP0TECv9GBMm/QAAAvxta279qKep/QAAAP0OFin9BGD4+y0QUv8YAgBpiQBODfwBoOHMAoX+aAND+0gDLf0NFA/82tbY/kE/QP0AAAD8FxAc/AwNLv0dL3b9Vmiu/QcN'
'~$b64_ico += 'Q/0aEiH9BgEG/BQRE/zZ2tr+ODI3/QwAAP0FM4f9MyaU/isAEPYABg0lAAAAAOABjoT/AbL/2wGL+bQEdP0MAAb9Pjw9/eXi5P5PTk/9AAAA/AAACPwfIT38NTtf/QUDGP0AAAD8GhkZ/NHR0f17dHj9CAAA/RgRLv01HHb6RwAn/hIEDrYAAAAA/wD/AbkLfxbuA5vu/wCk/P0BovufBmf9AAAA/To3OP3U0NL+q6ur/UVFRf1gXmH9ube2/iYlKP1+fn7919bW/npydv0NAAP9KgYd/UkHQf1UADH6GAQQ/xMDD0IAAAAA/wCqAwAAAADLB4hj/wis//UAnPj5AaH9lwdk/QAAAP0FCgT8fHV4/bm3uP2Eg4P9n5+g/pKRkf2moaP9Nyow/REA'
'~$b64_ico += 'Bf04Bif9VAI6/UYBLPkaBRH/GgQRrQAAAAAAAAADAAAAAP8AqgMAAAAAxROJof8Uuf/3AJ74/ACg/bwHfP0qBx79AAAA/AAAAPxcV1n9wLy//gAAAP0HAAD9GQAO/TMHJP04Ayb9HQQT+S0FHf9QAzPiUQA5Fn8AfwIAAAACAAAAAAAAAAH/AP8CAAAABbYchbP/KsT//xCw+f8Ao/vxAqD9jQ5l/SIJG/wSHBT8MToy/AcEBP0dCRX9IwYY/SUCF/w1AiD4fwJS/5IBYO9aADwzAAAAAH8AfwIAAAAAAAAAAAAAAAD/AAAB/wD/AQAAAAWUG2+c5ja6//8syP//ELT7/we0++8Op/yeDHL9TQA3/C8HI/wqBB37QQQs+nUFUf+yCHf/kwRg3CgA'
'~$b64_ico += 'GTMAAAAAVQBVAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQIBAgAAAAAAUQUxWKcfgNTfJKr/+xu2//8SuP//FsP+/xvI/f8Zu//sF63/1xWd/60QffJvDEyTAAAAEgAAAABVAFUDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH/f/8CAAAAAAAAAAlKACxchQtcrqENcd+sDXf3rQ55+6kPduyXDGnIbgdJhAAAACoAAAAAAQABAFUAAAMAAAAAAAAAAAAAAAAAAAAAKAAAACAAAABAAAAAAQAgAAAAAAAAEAAAxA4AAMQOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVAKoDAQAAAAIAAAAkCT8cB03QaQFY'
'~$b64_ico += '7qwBTuzcAUbr8wE86PoBMuf3AS/k5gAv38IAK9WIAB3EPQAAAAAAAAAAAAAAAAAAqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/wD/AQAAAAAAHE0kAEXDlgBj8+oAeP//AIL//wCJ//8Ajf//AIz//QF8//4BXv3/AUX9/wE//f8BOun9AS7bxwAizF8AAAADAAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgIAAgAAAQAAExdmdS0prPNANsH/RC+d/zcqgPsmLXH7Fzh0/AxKhv0GZKr9BYvZ/QGk/fwBof/7AHT/+gFR+v0BUP//AUL3/wEu'
'~$b64_ico += '2swAJMY/AAAAAAB//wIAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAICAAIAAAAADVcFTK6pCpj/wgKH/qIAWPlwADn8TQAo/ToAHP0rAA/9GwAD/QoAAP0AAAD8CiQ2/Qpcg/0Gm9n9AZ3//QBt//sBXvr5AVT9/wE45P4AKtB5AAAAAAB//wIAAP8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC/wD/AQAAAA95AU3F6AGb/64Bb/hIBC78HQYX/R8FGP0jBRr9IAgZ/RsMGP0GBAj9Q0FF/aKgof0KAAD8DgAA/BENFPwNTmf9B5Te/QCG//0Bafr6AV76+wFD9/8AMtiXAAAAAABV/wMAAP8BAAAAAAAAAAAAAAAAAAAAAaoA'
'~$b64_ico += 'VQMAAAAFawFGvdMCjP9VBDj4BAYC/SYEGP1EAiz9OwQo/SYFGv0KAAP9AQAA/QAAAP1hX2D98/T0/QgGCP0AAAD9AAAA/A0AAPwTExn9DGib/QGO//0Ac/z8AWb7+AFL//8BN9yTAAAAAAA/vwQAAAAAAAAAAAAAAABVAFUDAAAAAEsBMJSkAm3/KgMa+AwEBv1YAjj9XQE8/TgFJv0VAAz9BQAA/UdCRP2tqqv9vLm3/W1ra/3Pz9D+XFla/cC/v/1VU1P9BAMG/QMAAPwWAAP9EENp/QKL+v0AePv9AWn7+AFP//8AOd1qAAAAAABV/wMAAAAAVQAAAwAAAAAiAxRJZANB/ykDGfkbAxD9bAJE/VgBOP0xBSD9DgAF/SggI/2+vLv99vX0/bW0'
'~$b64_ico += 's/1bWlr9YF5f/drb2/4vLC39o6Ki/fHw7/3Rz879NTM0/QAAAf0ZAAP9EzRa/QGM+v0Bf/r8AW79+wFP8/cAMMgqAAD/AQBVqgMAAAABSAAkBzACHtckAxf+HAMR+mUCQP1RATP9LwUf/Q8ABf1COz398/Lx/ba0tP0lISP9AAAA/QAAAP1hX2L99vb2/gUBBf0AAAD9FxUW/Z+dnf38+/r9VlNU/QAAA/0bAAX9ED1t/QCR//0BgPn5AXH//wFK37kAAAAAAH//AgAAAABYADlZLQMc/xEFCvpLAjD9SgEv/SwEHf0TAAn9Ni4x/f38/P2IhYf9AAAA/AkCDfwVEB/8CwkV/TIuOP1ubHH9DwoV/BINGP0MBQz9AAAA/Gtoaf3////9SEVG/QQA'
'~$b64_ico += 'BfwbAAf9CV2k/QCQ//0BgPv6AWj3/wAqlDwAAAAAAQABAGMBPr0bBRH+JwMZ+kEBKv0nAxn9GwMR/RAJDP3k4+P9nZqc/QAAAP0TDRr9EQ8m/Q0LK/0ODi79CQcd/QAAD/wODCP8Dw0j/BEMHv0VDRf8AAAA/YF8fv308/P9FxUX/A8BB/wVEyX9Aofq/QGL//kBg//+AUi+ogAAAAClAGkiYQI89BMFDP4vAh78IwIX/R0IFP0BAAD9gXt+/efn5/0JBAj9EQoW/RIOJf0MDjb9BC+D/QYdZP0OEDP8ERMy/AoSQv0JE039Dg8y/RALHf0TCxT8AAAA/dPT0/2bmZr9AAAA/BYAAv0KUYn9AJn/+wGL/v8CXdDmAAAAEJoAZFthAj3/FQUN+yED'
'~$b64_ico += 'Ff0WBg/9EgUM/QsGCf3k5OT+bmtv/QAABf0VESb9DxEy/QcTYP0AffL9AEa4/QkPT/0MEET9AzaW/QBZzv0ID1f9DxEu/RMOH/wCAQf8Uk5T/fP08/0XFBb8CwIC/A4hM/0BmPf9AZL//AJu4P8DCjpGmABhhmMBPf8VBA76EwMM/QkABP0AAAD8NTAy/PHy8v4bFyf9CAMd/RAPMv0JDEn9ADCl/Qi2//0Ggun9AhiD/AUTbP0CYtL9BK///QAmoP0JDEb9Dwwu/AwGH/0GAxL95+fo/VRRU/0AAAD9CgQF/AOGz/0Am//6Anrt/wQcUnWfAGSdZgFB/xQDDPoQCQz8JyMl/SMiIv07ODr9YV9n/SUoRP0QJl39BSt8/QApof0dfeT9PL39/U3D'
'~$b64_ico += '/f0KPL39ABqi/TOg8P1D0v/9HYDl/QAon/0FKXn9ECZe/SAkQf1ZWF/9REJC/SQkJf0bEQ/9A26k/QGi//oCe+3/ChtIk6sAbqJrAkX/EQAI+ickJf35+fn9/////fb39/3v7u794PD//Tez//0Bsf/9TNb//Z/1//0oYvD9oNP7/VmI6P0FM9L9pOH8/Tdy8v2R4v/9Udn//QGt//0orf/91u3//fHw7/7w8fL9/////ZiMhv0AUIH9BKX/+gRy4f8UDDGhwgF+l3kBTv8dAhL6EQ0O/EVCQ/1GREX9U1FT/WVlbv1CSmv9FESQ/QZNtv0rYdb9la7y/QAozf2Hnez9xdL6/U917/3f6Pv9ACfL/TBPwf0uWrb9CEWb/RM+ff0+RWP9YmFq/VZU'
'~$b64_ico += 'Vv1HRkj9LSMh/QNUjv0Bmv/6C1W9/yAADpvUAo13pQFs/ycCGPoOAwj8FQAK/QAAAPwzLzH82dna/gwMJP0HBy/9CxFO/QATbf0BHYf9ARqI/SlMyv3p7v/+1+H9/put7f0AFJT9AxVl/QIMUf0ODDv9Dggo/QAADP3IyMv9VVNU/QAAAP0EAAD9A1iq/QCG//obK37/IgAAhMQAf0beAZD/VQE0/AoEBv1WBzn9DwUL/BEPD/3u7u3+U1Ja/QIDE/wSFC/9EBM1/RAUO/0OGVD9ABuZ/LnG8/7////+TGjN/QANYv0VFz79ERIy/RERKP0HBhX9Liwz/fb29v4rKCn9BgMD/Q0HCP0BYNj9CGL1+yoGNv8VAgVghwBaEeoBl+fSAYj/DwMJ/GQD'
'~$b64_ico += 'QP1CCCz8AAAA/JuYmv3Hx8j+AAAA/BIOG/wQDBz8EQ0j/RMUN/0ADWf9ZHvS/fz9//4XNJ79Bw5C/RMPKfwRDB39FA8b/QAAAPyWlJb9x8fH/gAAAP0QBAL9ChQv/QBp//0tIon+JQAT+AsLESwAAAAA4AGOpf8Bsf6sAm75OQMk/ZAEXf0DBAL8Hhgb/ff39/5raWv9AAAA/BQOFfwRCxb8Eg4m/QUNQfwjO5H9prPk/QMWaf0REDD9EQsb/BUOF/wDAAL8Kicp/P////5KREf9BgEF/RcAAP0AOp39HjvB+0UALP8UAxLRAAAABAAAAADVAIVD+wGi//8Bq/upAmr9pAJp/UcIL/0AAAD8VlBS/f////5VU1T9AAAA/Q4IDvwUDx38ExIt/AgR'
'~$b64_ico += 'QvwFE1L9DhM+/RQQJP0VDhf9AQAA/BEQEfzj4+P+pKCi/QMAAP0cAwn9EBQ5/Rc1qP1XAj35KAMb/xEDDYEAAAAA/wB/AgAAAALlApTJ/gGm//8Bo/rmAZT9xAF9/RMKDv0AAAD9aGRl/f////6GhYb9CQcI/AAAAPwAAAX9RkRT/aKhqv0NCh39AQAG/AAAAPw0MzT94uLj/r+8vf0QAwn9HgUU/SEGGv0jG179WgNC/DwCJPwSBA33HgAPIQAAAAD/AKoDAAAAAMIDfUP5BKX/+QCg+vICm/36AaH9oQNo/QYLBf0AAAD9SURG/eTk5P7m5ub9g4OD/SoqKv1jYWT98PDw/hgVGvxQTlD9ra6u/fr6+v6dmJr9EwMK/SAEFv0sBB39NwUu/WEB'
'~$b64_ico += 'QP1KAS35EwQN/xcDD5cAAAAAAAAAAwAAAACqAKoDAAAAANAHiqD/B7D/9wCb+e0Dmv35AaH9mQNj/QkLCP0AAAD8Fg0R/Xt5ev3g39/91tXV/W5sbf3Nzc3+aWho/fX19f22s7T9Rz1B/QsAAv0kBBj9LwQh/UICLv1kAUL9RgIs+w0FCP0bBBHsFQAKGAAAAAEAAAACAAAAAP8A/wH/AP8CVQAzD9MRktv/DrT/9gCc+u8Cmv37AqP9sQN0/SALGP0ABgD8AAAA/A4GCfwZGBn9Y2Bh/ePj4/4dGBn9HhUY/QUAAP0SAAj9KQcd/TgEJv1NAjX9VgI5/SIEFfwFBQP5QgMr/zMCH1oAAAAAVQAAAwAAAAAAAAAAAAAAAH8AfwIAAAAAbAVBL9Ab'
'~$b64_ico += 'l/H/Hb7/+AGg+vEAmP3/AqT94gSW/WEKRf0JCwn8AgoC/AAAAPxeWFv94uDh/gsDB/0NAQf9GwkU/SMHGP0qAxv9LQMe/R8EFf0FBQP9LAQc+IgCWv9ZATqRAAAAAD8APwQAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAAWQAwP8IhkvL/Nc7//xa0+fMAnP39AKH9/wOu/cQLi/1SDT/9CQcI/AMOBfwcIBv8DwcK/RoGEv0hBRb8JAUY/ScEGv0uAx79RQIr/JQBX/nBAX//ZQFApgAAAACqAFUDAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAAMAAONaIcet/7P87//zbP+voWsfr1BqT9/wOs/f8LtP3QEpf9eQta/S8B'
'~$b64_ico += 'IvwSBA38DgMI/RkCEP0qARv9RAAs/HUBS/mzBXX/qAZv/0YBLZcAAAAB/wB/AgAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAQAAAAAAF28MS6rFKJr//zXL//8ox/7/F7j6+g6s+/8Ps/z/Fr39+xm3/dcVn/23E4b8pBB3+6kQfPvAEo3/whOO/4MMW+woBRlkAAAAAP8AfwIAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMCAQIAAAAAAB8ABkp0ClG8rxaB+uIapf/5GLT//xW2//8Utf7/F7r9/xm///8awv//Gbr/2RWd/54PcOhZBzmOAAAAHAAAAAD/AH8CAAAAAQAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH/AP8CAAEAAAAAAAAEAAA3SQEshG0HScGFClvlkwtj+JUMZvuLC1/xdwlQ2FYFOKsjAA9kAAAAGQAAAAABAAEAVQBVAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoAAAAMAAAAGAAAAABACAAAAAAAAAkAADEDgAAxA4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQA/vwQAAQEAAAAAAAEAAAAFNbQwAEjnbQBD66cAO+nRADfo6gEz6PYAMeX5ATHh9gEz3+oAL9jSACrTqgAk'
'~$b64_ico += 'yHYAH784AAB/BgAAAAAAAAAAAAD/AgAA/wIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUDAAECAAAAAAAxAAAaDzOQcwZR0skDY/D5AW7//wJy//8BcP3/AW/5/wFp9/4AXPb+AUz3/gE/+P8BPPr/AT/7/wA78/8BMN/8ACnU0wEky4UAIsAtAAAAAAAAAAAAVf8DAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAQAA/wIAAAAAVQAAFRAjd4kBSs/tAGv//wB4//8Aev/+AID/+wCG//sAjP/7AI///ACQ//0Bkv/9AY/6/QF/+PwBZPj8AUz7+gFF/foBSPv+AUb8/wE79P8BLNj7ASjSqwAlxzcAAAAAAAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAQACAAAAAAANDTldCyym4xFJ6/8dSdz/JUK4+SQ9pPsfP5j9GUOS/RFJlv0MVqL9B2a3/QN30v0Bi+79AZ3//QCn//0Ap//9AJP7/QFu9/0BUfj9AVH8+wFV/fkBS/f9ATzy/wEt'
'~$b64_ico += '2vwAKdKaAB+0GAAAAAAAVf8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMBAAIAABUADCQMRaFOG53/dxih/5EFbvmQAFf8hABN/XIAQf1cADT9SAAm/TgAGv0oABD9HAAM/RIHEP0OFyX9DDRO/QlZif0FhMr9BKr7/QC4//0Amv/9AWn3/QFY+f0BXPv9AVj8+gFJ8/wBOO7/AS/Y4wApyFAAAAAAAH//AgAA/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwEAAQAAAAAgSwM5zKAHh//NAIf60QB7+7oA'
'~$b64_ico += 'ev2YAmj9cARP/U8FOv08Bi79MgYp/S0HJf0kBh/9GgYW/RMFD/0GAAD8AAAA/AUAAP0NBQj9DSU3/Qxgi/0Io+P9Abj//QCK//0BY/f9AWL6/QFj/fwBWPj5AUHt/wEy4f8ALNCDAAAAAAAA/wEAAP8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAQABAAAAAChXAjfg0QGK/+8Am/nFAob9gARZ/TwFKP0SBgv9CgUG/RUEDf0eAxP9HgMU/RoEEf0VBA79FAcO/QcCBf1EQkT9kpOV/TQ0N/0EAwX8DAIF/AsAAPwODxn9DlN1/Qml4/0BpP/9AHH6/QFn+P0BZ/z9AV/7+wFH7/oBOez/ADLVoQAA'
'~$b64_ico += 'AAIAAP8BAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIBAAEAAAAAIE0CMeHkAJf/5QKZ+XkEUv0jBRb9AAYA/QkFBf0tBB39QAIr/TsCJ/0sAh39IAQW/RoGEv0WCBD9FQwR/QAAAP17env9/////V5dXf0AAQD9Eg8T/Q4LEfwLBQr8DAAA/BAQG/0Pa5P9Baf9/QCB//0BbPf9AW37/QFk+/0BTvP4AUD0/wE42agAAAABAFX/AwAA/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAn8AAAIAAAAPNwIi0t0Bkv+6Anv5LwQf/QQFAf0LBQb9NwQj/VoCO/1OATT9NQIj/SQDGP0dBhX9FwYQ/QkA'
'~$b64_ico += 'A/0AAAD9BgAC/QAAAP1ycXL9+/v7/lhWV/0AAAD9AAAA/AAAAPwLBgr9DwwT/AwECvwPAAD8EzJH/QiT3P0AjP/9AXP3/QFw+/0Bafv9AVD1+AFE9/8BONiZAAAAAAA/vwQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwAAAAAcAhCtuwJ8/5YDZPkQBAn9DQQH/CAEFP1ZAjj9agFE/UkBMP0vAh79JAQX/R0HFP0IAAL9BQAB/TMuMP11cnL9u7u7/VtYWP1lZGX9/////ktKSv1kYmL9m5qa/UJAQP0IBgf9AAAA/Q4IDfwQCxP8EAAD/RQRHf0Kd7n9AJH//QF1+P0Acvv9AWv7/QFR9fkBR/r/ADnXbwAAAAAAVf8DAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAABVAAADAAAAAAkCAmx+AlL/hwNa+QwDBv0WAw38LgMc/XICR/1oAUP9QQIq/S4CHv0kBRn9FgIN/QQAAP1DPkD9tbOy/f////3////9/////WllZf1jYmP9/////kdFRv2FgYH9/////f////3OzMv9WllZ/QQBAv0GAAP8Eg0U/RIDDP0XAw39DWel/QCR//0Befj9AXj7/QFv+/wBVvv6AUjw+gA0yjUAAAAAAFWqAwAAAAAAAAAAAAAAAAAAAAIAAAABBwAAIjoCJPNvA0n8FQMM/BgDDv0yAx/9eAFL/WEBPv0+Ain9LwIe/SUGGf0QAAj9FQ4R/ZeVlP3////9/////bi3tv1gXl79Liss/QUFBf1zcXL9/////lZV'
'~$b64_ico += 'Vv0NDA38TUtL/aCgn/3//Pv9/////ba1tP0kIyP9AAAA/RQMFP0TBRL9GQEL/Qxkpv0Akf/9AXz4/QF8+/0Bbfr6AVz//wFE4tEAAEgHAH//AgAAAAEAAAAAAAAAAAAAAAMAAAAAKAEZqjsDJv8hAxT5FgMO/S8DHf11AUn9WgE6/T0CJv0vAh39JQYZ/Q4ABv0nISP9zMrK/f////3Jx8f9QkBB/QMAAvwAAAD9CQMI/QAAAP10c3T9/////lpYWf0AAAD9AgAA/QAAAP0rKiv9rKqq/f////3o5+b9QD4+/QAAAPwVCxT9FAUT/RoEEP0Jb7z9AI///QGB+P0Bffv9AW37+QFd//8CN8ByAAAAAABV/wMAAAAAVQBVAwAAAABRADQ1NQIh/RsD'
'~$b64_ico += 'EPsZBBD9IgQV/WYCQP1WATj9OwEm/S4CHf0lBRj9DwAI/SkiJf3d29v9/////Y6LjP0KBwn9AgAC/BILE/wSDBb9FA4Y/AAAAf12dXf9/////lpYW/0AAAH9FA4V/RILEf0FAAP9AAAA/Wpoaf3////99PPz/UJAQf0BAAD9FQsW/RUDD/wXECL9A4Tf/QCL/f0Bg/n9AXv6+wFv//0BTt7rAAA1EwD//wEAAAACVQBVAwAAAABcADqmLwMe/xYEDfkVBA39SwEw/VEBNP03ASP9LAIc/SMEF/0WBA39FxAS/dHPz/3////9dnR1/QAAAP0PCBD8EwwY/A8KGfwPChz8Dwsd/QsIFv0iHyn9Pz1E/RwZI/0LBxP8DwoW/Q8JFP0RCxP8EgoR/AAA'
'~$b64_ico += 'AP1VUlP9+/z8/erp6f0pJij9CAIF/RULF/0XAAf8ES9T/QCV//0Bhfn9AYL7/AF8/fkBav//Ai2WdwAAAAAAP78EAAAAAIQAVRtkAT7zHgQT/g8FCfwtAx39SwEx/TMBIf0pAhr9IAMU/RsGEv0FAAD9paGj/f////2IhIb9AAAA/RQLFf0RChj8Dwsd/A4NJvwODy39DQ4s/Q8NJv0LBxr9BAAS/AsIG/wPDCL8Dwwi/A8LHv0QChf9EAkS/BQME/0AAAD9Y2Bi/f////3EwsL9CAUH/BAHDfwTCRX9FwAG/QhjqP0Alf/8AYb3/QGG+fsBff/+AUe+2QAAAAYA//8BAAAAAIMAVGdmAkD/DwUK+RcFDv08ASb9MQIf/SUDGP0fAxP9GwcS/QYA'
'~$b64_ico += 'Af1OR0v9/////b69vf0GAgT9EgoT/RILGP0RCx/9Dw4q/QwROf0JD0P9CRFC/Q0QNf0PDyn8EA8o/A4OK/wODzD9DQ8y/Q4PL/0PDCL9EAkY/BAIEf0UCxH9AAAA/Z6cnf3////9bGlr/QAAAPwUDBT8EwIK/RIdNf0Bk/X9AYv8/AGH+vwBhf/7AWDk/wQMPD8AAAAAAAAAAIMAU65cAjn+CwYH+iQEF/0vAh79IQMV/RsEEf0XBA/9FAUN/QgDBf3JyMj9+/v7/TUvNP0GAQb9FAwZ/REKHf0QDSj9DRE4/AYTVv0BUbr9AiJ6/QkRR/0NEDb8DhAy/AwROvwIFE79BhZc/QoSRv0OEDP9Dwsh/RAJF/wSChP8CwUK/RsXGv3r6+v95ubl/RUR'
'~$b64_ico += 'E/wLBAj8EAkS/BMAA/0HZ6r9AJv//QGL9/0Biv/5AXr//wMkbooAAAAAuQBzC4cBV95QAjL/DwYJ+yUDGP0fAxT9GAQP/RQFDf0TBw38BAAB/D86Pf3////+qqiq/QAAAf0UDBn9EQoc/RENJv0PETb9CRJL/QInkf0BmP/9AUe//QQSZP0LFkr9DRRE/QgQTfwCNJf9AGjb/QMUcP0LFUn9Dg4w/RALH/wQCRb9FAwX/AAAAP2BfoH9/////WJfYP0AAAD8EQsR/A8AAfwLMk/9AKH//QGP+f0Bi/r7AYj//wI1h8UAAAAAqABuLIQAU/hOAi/+FQUN/B4EE/0WBA79EQUL/Q8FCv0SCQ38AAAA/YiGh/39/f3+SkdN/QIBC/0SDiH9EA0m/Q8Q'
'~$b64_ico += 'M/0NFUX9BRJo/QBSy/0Aq//9AHjq/QEaj/wHGWH9ChlZ/QQTcP0AWtD9AKj//QA2tv0FFWX9DBNB/Q4NLPwPDCL8EAwe/AYDDv0oJSz9+vr7/bSzs/0AAAD8DgkN/QwDCP0MDRT9ApPk/QCY//0Bi/f8AY3//wNBl+sLAAAXpwBuTIQAU/9OAS/8FwQP/RcED/0RBQv9EQgM/RAIDP0RCg38BwQF/Nva2v3////+HBoo/QwKI/wPEjD9DhM6/Q0WRv0JHF79AR2W/QOM8f0Nu/39ELD//QE5wfwDGn78Bh5z/AEcmv0Hiu/9B77//QJ76/0BGZX9CBtb/QwUQvwNEjf8DhAu/RAPJ/0HBRP819fY/v////0aFhj9CQUH/A8LD/wMAQH8BHiy/QCi'
'~$b64_ico += '//0Bi/X9AJD//gRInvwJAAA3tQB2YYcBVf9SATP7GAQQ/BIFDPwKAgb8AAAA/AAAAP0AAAD9AAAA/ExKTf1HRlL9AAAZ/QQFK/0JCz39Bw9V/QUTb/0AEY/9BDvL/S7C//00s/r9SdP//SF45/0AG6L8AiCS/Qc4wv03wP39OMf7/SvC/f0EPc39AA+N/QUSa/0IDVL9Cgo9/QUFK/0AABT9MzE9/VhXWP0FAgP9AAAA/QAAAP0DAAD8BV+I/QCp//0BivT9AJL/+wVMn/8MAABRvAB3a4sBWP9SATb6HgUU/QgCA/wiHR/9npyc/Z+en/2fnp79n56f/ZCPkf2Skpn9l5yt/V+HtP0Rb8H9AG/P/QJ+3f0dh+f9Qq72/Wzb/P0gZfb9fNj7/XjK'
'~$b64_ico += '+v0CLsv9AB6y/Slo4P2B7v/9OYv3/WHM/P1Iuvf9HYXm/QB72v0BbM39CmvC/VmEtf2Um639lZWb/Y6Njv2dnJ39nZyc/aOjpP1ANTL8AkBf/QOu//0BivT9AJD/+wlHlf8UAABlwQB+a5cBYf9OADP6KQYb/QAAAP02MTP9/////f////3////9/////f////3////9/////ann//0Zuf/9AL7//SnZ//1v8P/9ovn8/Y7I+P0AJ+f9hrP2/eX///0zY+b9ARrN/X6t8/3M///9D0Xt/V6Q8v29///9cu///SfW//0Auv/9DLX//ZDe//3////9/////f////7////9/////f////1vYlz9AC5K/QWp//0Ch/X9AI7/+xA0ev8cAABrxACCYK0B'
'~$b64_ico += 'cf9NATH7MgMh/QcDBPwYEhT9W1la/V1aW/1cWlv9XVtd/U9OU/1QUF79W2F8/T5Zkf0MUq79A1rH/SRs2f09bun90uf//XqW7/0AFM39T3Pr/f////2RqfT9ACrk/ePs+v3T4fv9AC3W/RE4zP1Wdtr9QG3P/SFhwP0FU6/9CkuY/TdThv1ZX3j9VVRh/UxLT/1aWFn9W1ha/V5eYP0nHhz9AzhZ/QKd//0Bgvf9AH//+hoaTv8gAARnuAB4SMUBgv9dATv8NgEj/BAFC/wJAwX8AAAA/QAAAP0AAAD8AAAA/ISChP19fYb9AAAd/QMINf0JEE39BhVt/QAZh/0AFqX9K0zK/Rk8vP0AIar9DDfS/ejs+/7g5/r+PGv2/f///f6VqvP9AB25/QMj'
'~$b64_ico += 'lv0AE4n9ABF4/QMPY/0LDk79DQs6/AgHK/0AAA/9W1lj/ZiXmf0LCAr9AAAA/QAAAP0CAAD9BUJx/ACP//0Ae/39BmTi+yQEJv8bAxVUoQBpKdMBi/eTAV//MwEf/B8DE/0FBgT8OAcl/RYIEPwODAv8BQQE/M7Ozv3////+Hh0u/QsMKf0PFTn9DRdF/QwbU/0LH2L9ABdv/AMacf0IJIL9ABmv/Zap8P3///3+yNX5/v////5Pb979ABaW/Q0ebP0PG1v9DhlP/Q8XRP0OFDr9DxEw/REQJ/0GBRL92NjY/v////4VEhP9CQUG/Q0LD/0KAQH9A0qQ/QF+//0Adv/9GTmg/SMAEP4VCCI8jQBVCdABiNvcAZD/TQEv+yUCF/0BBQH9WAM5/S4D'
'~$b64_ico += 'Hv0FCQX8AAAA/XVzdP39/f/+T05W/QEBD/wRESn8Dg8v/Q4RNv0OEz79EBZD/Q8XSf0NHGD9ABeM/Dtd1/39/f/+///6/vDy/f0YPML9Ahh2/Q8XUP0OE0H9DxE4/Q8PL/wPDSf8Dw0h/QcEEv0iICf9+Pj4/q+vr/4AAAD9DAcJ/QoGCP0JAQD9A1W7/QB0//0FY/T8Lw1T/xwBEfAXBx8gAAAAAM0BhKr6AaL/tAFz+SUBF/0HBAT9VwM3/WoCRP0ABwD8BQAC/CwoKf39/f3+s7K0/QAABP0QDR39Dgwe/A8NI/0QDij9EA8s/RARNf0OFkr9Bhxx/AQosv3N1vf+/f/9/rzH8/0AHZ/9DBlb/RASPf0QDzH9EA4o/RAMIf0PCxv9Eg0a/QAA'
'~$b64_ico += 'APxvbnD9/////mFfYP0AAAD9DwkN/QsDA/0JCxf9AmHn/QBv//0jMKb7MQAn/xcEE9I/AD8EAAAAAM0AhWf0AZ7//wGi+YoBV/0FAgL9MgMg/bQCdP0HBQX8DggK/AAAAP2xsbH9/////jw6Pv0BAAT8EQ0X/A8KFvwQCxn8EQwd/REOJ/0PEjr9DxtX/QASifx1jN79/////neO2v0AEHz9ERdK/RAPMPwSDSP8EQsc/RAKF/0QChP8DAgO/QwKDP3d3Nz+7Ovs/hYTFP0JAwX9DwgO/Q0AAP0JIFD9AGr//Q1M1v1FBE75IgMe/hQDEJ8AAAAAAAAAALQAcx/qAZb29wGc/v8BpPxuAkf9AAQA/cMBff1XAzn9AQkB/AcCBP0yLzD9+vr6/s/P'
'~$b64_ico += 'z/0LCQr9CwcM/BALEfwPCRL8EAoW/REMHvwQDy39DxVD/QITZfwkQar9/////TxVsv0ADl79ERM8/RINJv0SCxr8EAoU/Q8JEPwTDRL8AAAA/Hp5ev3////+fnt8/QAAAP0VCg/9EQYP/REAAP0DQbb9Al73/UAPXv1CATX6FwQS/xgCEl4AAAAA/wD/AgAAAADfAYy0/wGl//kBoPr/Aab9WAM4/U8DM/3VAYn9BgYE/REKDPwAAAD9gH1+/f////6hoKD+AAAA/AwHC/wQCxD8DgkQ/BALF/wRDSL9DxEx/AwVSPwHHGz9bX24/RUoeP0JEkb9ERAv/REMHf0RChX9EAkP/BMNEfwAAAD8PDo8/fn5+f7b2tr9FQ8Q/REFC/0VBxL9FgEC/Q8W'
'~$b64_ico += 'Pv0AWv/9Mhps/VkAOvwmBCD+FgMO8x0AExoAAAAA/wCqAwAAAADCAHxM+gGi//kBoPv5AaD9/wGl/W4CRv3DAnz9eQNO/QAHAP0SCQ39BAMD/a2srf7////+mZiY/gQDBP0EAQP9Eg0R/BAKEv0QCxn8EA0k/BASMvwGDTr8AAA2/AcOP/0SEjT9EQ0i/BAKFvwRChL9Ew0R/AAAAPwuLS395OTk/vv7+/5FPkH9CQAD/RsIFP0aBBH9GQMN/QZBu/0sH3b9XAAz/UIENPkVAw7/GQIRrQAAAAAAAAADAAAAAP8A/wEAAAAD3gKPzf8Bp/75AZ/6+QGf/foBof3IAYD96QGW/TAFH/0FCQT9DgYJ/Q0MDP24t7f+/////rq5uf0kIyP9AAAA/AoF'
'~$b64_ico += 'CfwTDRX9FRAe/QgHG/1GRlj9lpag/Tg3TP0KBxz9FRAd/BMNFfwIAwf9AAAA/UdGRv3p6On+/////WdhY/0IAAD9HwgX/R4FFv0gAQ39FyNo/S8baf1ZACz9VgNA/RkDEPsYAxD/FwMPQgAAAAAAAAADAAAAAP8AqgMAAAAAuQN6TfgDov/9AKL69wKg/fQCnP3zAZv98wGc/ccCgv0RBgv9DAoJ/Q0GCP0MCQr9n56e/v////7z8/P9dnV1/RcWF/0AAAD8BAAG/QAAAP19fIL9/////l9dZP0AAAH8AwAF/AAAAP0fHh79j46O/v////7////9Zl9i/QoAAf0hBxf9IgQZ/SgDGP0qCjH9OA5H/VgAMP1iAkX9IgMV+hYEDv8YAw/FAAAAAQAA'
'~$b64_ico += 'AAIAAAAAAAAAAAAAAAD/AP8CAAAAAM8Fibv/BK3/+QCf+vYBnv3xApv96gKX/fcBoP2sAnD9CAcF/Q4KCv0PBwr9AQAA/WZkZP3s7Oz+/////urq6v2Tk5T9UlFS/RIREf1wb3H9+/v8/lRTVf0XFhf8WFZX/Z2dnf729vf9/////tLR0f1EOz79CwAC/SMHGf0mBBr9LQQe/TYDJf1BAzH9XAA6/WsCR/0pAxr9EQQL+hkEEP8TAwtCAAAAAAAAAAMAAAAAAAAAAAAAAAD/AH8C/wD/AZUGXSnjCpn2/wSp+/cAnPz2Ap/98QKc/egClv33AaD9pAJr/QgHBv0LCQj9FAsO/AAAAPwgHR39iYiJ/erp6v3////9/////Xd0df1iYWL9/////kZF'
'~$b64_ico += 'Rv2WlJX9/////f////3Y19f+cWxt/RgJEP0QAAf9JQga/SgEG/0uAyD9OAIm/UMCL/1hAUL9aQJF/SgDGv0MBAf6GQQQ/xYCDawAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAqgCqAwAAAACjBGhw9xKt//8GqPj3AJ399gKf/fECnP3pApb9+AGh/bEDdf0VBg/9AggB/RYMEPwKBAX9AAAA/RoWFv1TUVH9mpiY/U5MTP1pZ2f9/////k5MTP1eXF39j4uM/UZAQv0VCg79CQAA/RsEEv0lBxr9KQQc/TIDIf06Aif9SwI0/WYBRP1XAjj9HgQS/QQEAvsfBBT8KQMa7hEACB0AAAABAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoA'
'~$b64_ico += 'qgMAAAAApwhur/8eu//9C6r5+ACd/fcDoP3yA5396gKX/foBof3RA4r9OQcp/QAHAPwOCQn8FQwP/AsFBvwAAAD8AQAA/QAAAP10c3P9+/v7/llXWP0AAAD8BQAA/QkAAf0XBQ/9IAgX/SIFF/0nBBv9MgMh/UADLP1TAjn9WwI9/TgDI/0OBAj9AAUA/C8EHvlcAzz/IgIWWgAAAABVAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8AAAL/AP8CEQAAD6UKbtL/KcL//xay+fgAn/34AJ/99QOe/e4Cmf34Ap/99QOi/YAIW/0OCQz8AAYA/A4ICvwTDA/8FRAR/AEBAfx8env9/////l5dXf0BAQH9GQ4T/BkJEf0cBhP9IQUW/SkE'
'~$b64_ico += 'G/00AyP9QQIr/UQCLv0zAyH9DwUI/QAFAP0HBQP9XQM++JkCZf8xAR+QAAAAAD8APwQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AAACAQABACkAAB+bC2ng/jHF//8twvn4CqX9+gCf/fkBof30A5799gGd/f8Drf3TCpP9WAxD/QYHBfwABgD8DQoK/AgDBfxNSUv9paOk/Tw4Of0GAgP9EwgN/BMFDf0XBQ/8HQUT/SAEFP0dBBL9EQQK/QIEAP0ABAD9GgUR/VEDNf2xAXb4vgF+/zUCIbEAAAACVQBVAwAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQBVAwAAAAAgAAAnigtd3vUz'
'~$b64_ico += 'wP//QtX49yW4/foHp/36AKD9+QGg/fYCn/3/Aqn9/wm0/ccRkv1YDUT9DAYL/AAEAPwAAAD8AAAA/AwBB/wVBg/9GQUR/R4FFP0gBRb8IAUV/SAEFv0nBBn9OAMl/VgDOv2CAlP9qwBs/d0Aj/iyAXb/LgEbugAAAAn/AP8BAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMAAQAACAAAHm4GR8zaKqn//0fd+vxCz/z4I7f9+gqp/foCpv35AqX9+AKi/f8Gr/3/ELn91hWd/X4OX/0xCSb9BwcH/QADAPwCAwD8EQML/SADFf0uAx/9PgMp/U0CNP1gAkH9cgFK/YIAT/2dAGH7vgV9+4wE'
'~$b64_ico += 'W/8oARerAAAACAIAAQAAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVAFUDAQABAAAAAAxJASqipRp6//o4yP//RNr5+zrI/PgkuP36E7D9+gmq/fgHp/33B6f9/w6x/f8Wvf35GLb9yRSV/YsPZ/1VCkD9NAYm/SYFGv0jAxj9KwMd/TkDJv1LAzP9cgVM/KwMePm8EIX/bQpL/yABEYQAAAAAAgABAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfwAAAgEAAQAAAAAAIgAKX2YLRObDH5L//S7F//8x'
'~$b64_ico += 'zvn/KcX7+R+4/fgWsP34EK399w6s/fYQq/36E7D9/xe6/f8awv3/GsD99hm2/eQXqP3VFZz90hWa/OEVpfv4Gbj58Bqx/6oTfP9NBTHVDgAARwAAAAB/AH8CAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAF/AH8CAAEAAAAAABgvABeMaApH8LYXhv/uH7P//x7A/v8cwvr/GL36/xS3+/8Utfz7E7L9+RWy/fgXsv38GLb8/xm9+/8Zw/r/Gcj7/xvC/+kYqv+lEHb/VAY25h0ACnoAAAAKAAABAFUAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwEAAQAAAAAAAAAAHigAEHlOBTLMeQpS+aoQd//NE5L/4xSj/+8Vqv/1Fa7+9hWx/fQXrv7tFqr/3hWf/8UTjP+bD27/aQlH9j4DJMQeAAltAAAAFAAAAAAAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVAFUDAAABAAAAAAAAAAABBQAAMiQADXE2AR6pSAMs0FYE'
'~$b64_ico += 'NepfBTz4YQdA+10GPPZTBDTmRQMpyzIAGqMeAAlrBQAALAAAAAAAAAAAAAAAAD8AAAQAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKAAAAEAAAACAAAAAAQAgAAAAAAAAQAAAxA4AAMQOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAP38EAAEDAAAAAAAAAAAAJAAABwAo1jIANORrADHlnwAw4MgAMuPgATLm7gEz5fYBM+L3ATLd9AEx2+sBLNLaACfMvAAiyJIAIsdhACLFLAAA'
'~$b64_ico += 'VQMAAAAAAAAAAAAAAAAAP78EAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAVQMAAQMAAAAAAGYAAAUOIGhHBkW+mgJb6dYAYff4AWb//wFk//8BYP3/AVr4/wFS9f8BR/P+AD3z/gA58/8BO/T/AT/2/wE99f8BOfL/ADLm/wEr1vUAJ9DPACPKkQAjw0AAAH8CAAAAAAAAAAAAVf8DAAD/AQAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwABAwAAAAAANQAAExUVUXQKP6/VBFzr/wJu//8Bcf//AXL6/gF2+vsBfPr6AX77+wGB+/wBhfz8AYT7/QF7+v0Bavn9AVP5/AFB+PwBPfn7AUP6+gFE+vsBQPf/ATz1/wE07f8BK9j/ASfO0QAlyHUAJLYVAAAAAAAAAAAAVf8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAABVAwABAQCfAAAIJwYqcw8xm+QCWPP/AGr//wBv//sAdP/5AHj/+wB8//wAgf/9AIT//QCH//wAiP/9AYb9/QGI+v0Bjfj9AZT4/QGU+v0Ch/v9AWn6/QFO+v0BRvr9AUn7/AFM/PsBSfz5AUHz/AE36f8BL+L/ACrT5gAnzYEAGq4TAAAAAAAA/wEAAH8CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAACAAABAAEAAAAuAABHERxw0ABG5f8AWv//CFfz+RNU2fsWU839FlHB/RVUuf0SV7X9DVy3/Qljwv0Gcc39A37f/QGJ8/0Ak//9AJv//QCc//0Amv/9AJv7/QGe9/0BlPn9AXT7/QFU+v0BTfr9AVL6/QFR/P0BUPz7AUf1+QE35v8BMOT/ASzV4QAlyGYAAAAAAAAAAAAA/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAQABAG0AAAcaCieOGSKW/zIz1v9cIqv5cQ96/HMH'
'~$b64_ico += 'YP1tAk79YwBA/VYANf1HACz9PQAh/TIAHP0pABj9IQQY/RkMH/0RFyz9CypH/QdFb/0FaKP9BIrX/QKh/P0Aqv/9AKn//QCo+/0Bmfj9AXD6/QFX+v0BWfr9AVj6/QFW/P0BU/v8AUTv+QA04/8BMOL/AS3TugAfuCgAAAAAAFX/AwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAQAAAAcAACEkBzHFXBWS/5kPnfu1AGz7rABi/aAAYv2XAGH9jAFg/X4CW/1vA1L9XgNJ/U4FP/1BBjT9NQYq/ScFH/0dBBb9FgIM/REA'
'~$b64_ico += 'A/0QAAD8DwEB/A4MEf0LJjn9ClZ7/QqKyP0FrP/9ALf//QCv//0Bjvj9AWf6/QFf+/0BYPr9AFv7/QBa/P0BUPb8AT3n+gE25v8BMNjvACbIXQAAAAAAAP8CAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/AAAEAAAAAAgAADpAAy3knwaA/80Ah/nEAHf9wgGF/cICh/2zAnv9lAJl/XEDTf1UAzn9PAQp/TEFIv0qBR79KQUd/SYEHP0iBBn9GwUV/RQGEf0QCBD9AgAE/AAAAPwAAAD9CwAC/QsAAP0NBQn8Dis9/Q5rl/0Jpev9Ar3//QCm'
'~$b64_ico += '//0BePf9AWb6/QFm+/0BY/r9AWL8/AFa+v0BRu36ATbi/wE04v8AK86NAAAAAAAAAQAAAP8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/AAAEAQAAAAoDA0dNAjD0wQGA/9oAjvnbAZT92QKV/a4Ddf1pBEf9MgQh/RIGDP0CBQD9AwUB/RAFCv0aBBH9HgMU/R0DE/0YBBD9FQQO/RIFDPwSBg39CAMF/UI/Qf1tbGz9UE9R/QcFCPwLCQ/8CwcN/AoAA/wLAAD9DxYi/Q9chP0Lqer9Arn//QCK+/0BbPj9AWv7/QFo+v0BZPv9AV/7/QFL8fwBO+T6ADjp/wAw'
'~$b64_ico += '0qoAAH8GAAAAAAAAfwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/AAAEAAAAAAsDA0RIAy33xwGE/u0BnvrnApz9qQNx/UoFMf0RBQr9AgYA/QEFAP0SBQv9LAMd/TsDKP06Aif9MAIg/SYDGf0dAxT9FwQQ/RMEDf0QBQv9EgkO/QAAAP2ioqL9/////c3Nzf0CAAH9DAcL/AsGCv0LCA38CwkQ/AsDCfwMAAD8EBUh/RJtlv0HtPv9AJ3//QFy9/0Bb/v9AW36/QFo+/wBZPz9AVH0/QA+6PkBPe7/ATPWtgAAnwgA//8BAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVAAADAAAAAA4ACTQ4AyLxxAGC/voApvvFA4T9UAU2/QsFBf0JBQT9CwUG/RcFD/07Ayb9TgI0/UgBMf04AiX9KQMb/SEDFv0bBBL9FgUP/RQGDv0UCQ/9EgkO/RILDv0AAAD9l5aW/fz8/P2/v8D9AgAB/Q4JDP0PCg39DQgM/AsGCvwMBwz8DAkR/AsCCfwOAAD8Eys//Q6TzP0Cqv/9AHn5/QFz+f0Bcvv9AWz7/QFo+/0BV/f9AUHr+QFC8v8BNtiyAABVAwBV/wMAAP8BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAACQAEhwlAhXiswF1//oB'
'~$b64_ico += 'pvqIBFv9FgQN/QwEBv0WBQ79EAUK/TYDIv1iAj/9XAE9/UICLP0yAiH9JwMa/SADFf0aBBH9GAYR/RUIEP0LAAb9AAAA/QAAAP0GAQP9AAAA/ZmYmf3////+wcHC/QMAAfwBAAD9AAAA/AEAAPwLBgn8DwkN/QwHDPwMBw38DQkR/Q4ABfwTBhD9EmWP/QSo//0Agv39AXf5/QF1+/0Bbfr9AWr7/QFX9/0BQ+74AUX0/wE11p0AAAAAAD+/BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAA5kAZgUTAgrDkQJe//EBoflYAzv9CgME/RsEEPwVBA39GwQR/VoCOf1zAUn9VgE5/T4CKP0xAiD9JwMZ/R4E'
'~$b64_ico += 'FP0aBhL9FwYP/QUAAP0BAAD9JB8h/VxaW/2UkZH9rqyr/QgFBv2WlZb9/////sLCwv0BAAD9hYOD/YGAgP03NTb9BgMF/QAAAP0KBQj9DwkN/A0GC/wOCRD9DwYQ/RMAAv0TPlz9BZ3y/QCI//0BePj9AXX7/QBv+v0Bbfv9AVb2/QFH8PkBRfb/AjXUcwAAAAAAVf8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwEAAQAUAQmMWwI6/+ABlflFBC39DQMG/SIDFfwTAwv8LwQd/XUCSv1wAUf9TwEz/T4CKP0xAh/9JQMY/R0EE/0bBxP9CgAE/QYAAf1HQ0X9p6al/efl5P3////9/////f//+/0MCAn9lZSV/f//'
'~$b64_ico += '//7Dw8P9AAAA/dLOzf3////99fLw/cPCwP1mZmX9DgwN/QAAAP0OCAz8DwcM/Q8HDv0RCRX9FAAE/RUnPv0GkeT9AIv//QF6+P0AePv9AXT7/QFv+/0BWfn8AU72+gFF7fwAMsw9AAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwAAAAAiAxNCKQMZ/7UDefpIAy79DgMH/SMDFv0TAwv9PQMm/YMCUf1qAUT9TAIy/T0CJ/0wAh79JAMX/R0FFP0YBhD9AQAA/TYyM/2zsrH9/Pr4/f////3////98e/u/c3My/2bmpn9BAMD/ZeWlv3////+w8PD/QAAAPyNjIz95ubm/f////3////9/////dHRz/1YV1f9AAAA/QgD'
'~$b64_ico += 'BvwQCQ/9EAYO/RMKFv0VAAj9GB0y/QeM3v0Ai//9AX74/QB7+/0BePv9AXD7/QFZ+PsBUvz/AUPj3AASkQ4Af/8CAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAJVADgJGwIP12YCQ/9YAzn7DgMH/SMDFv0TAwz9QwIq/YIBUf1kAT/9SwEw/TwCJ/0wAh/9JAIX/R8GFf0TAwz9BwAD/Xp3eP3z8vD9/////f////3Qz8/9dXV1/S0rLP0LBwn9AgAA/QAAAP2ZmZn9/////sDBwP4DAQH8BQED/RoXGP1YV1f9tbW0/fz6+f3////9///9/aempf0WFRX9AwAB/RIKEP0QBg79EwkX/RcADP0YHDP9BYzk/QCJ//0Bgfn9AX77/QF6'
'~$b64_ico += '+/0BbPv9AVv4+gFX//8AN8mTAAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAFUAAAMAAAAAKgIbeDADHv9EAyz6FwMO/SEDFf0UAw39QAMo/X4BT/1fAT39SQEv/TsCJf0vAh79JAIX/R8FFf0QAQn9EgwO/ayrq/3////9/////eHg4P1paGj9DwsO/AAAAP0FAAT9DQcM/RIMEf0AAAD9mJiY/f39/f7AwMD9BAAD/Q8JDf0IAgb9AAAA/AAAAP1GRUb9xsbG/f////3////91dTT/S0rLPwAAAD8EwoR/BEFD/0VCRf9GAAL/RYlQf0DkfP9AIf8/QGE+f0AgPv9AXr7/QFr+/wBYP/7AU3r+wAeiTIAAAEAAFWqAwAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAIAAAABSAAwFTYCIusmAxf9HQMS/B4EE/wWBA79NAQh/XYBS/1bATv9RwEv/ToCJf0uAh39JAIX/R8FFP0QAgn9GBMV/cTCwv3////9/////a2srP0eHB39AAAA/A4HDfwTDBP9EAoS/Q4JEf0RCxP8AAAA/Z6dnv3////+x8fH/QUBBP0PCQ/9DgkO/RELEP0QCQ79AAAA/QgGB/2BgYH9+fn4/f////3o5ub9NjU1/QEAAP0TCRH9EgYQ/RUJGPwZAAf9ETpi/QCX//0Bhfn9AYX6/QCC+/0Befv9AWv6+gFk//8CPL66AAAAAAB//wIAAAAAAAAAAAAAAAA/AD8EAAAAAFQCNH89Aib/GQQP+R0EEv0XBA79IQQU/WYBQP1ZATn9QwEs/TkC'
'~$b64_ico += 'JP0uAh39JAIX/R4FFP0UBA39EAsN/cTBwf3////9/////YSChP0CAAD9CgMJ/BMMFPwQCRP8DwkU/A8JFf0OCRX9EgwY/QIBBv2GhYf93+Df/qenqP0GAgn9DgkS/Q0IEf0OCBD9DgcO/REKEP0OBwz9AAAA/VVTU/3z8vL9/////ejn5v0rKSr9BQED/RMJEf0TBhH8FQkY/RkAB/0KW5j9AJf//QGG+f0AhPv9AYD7/AF4+/wBbv/7AVPo/wQUWj4AAAAAAABVAwAAAAAAAAABAAAAAFUAPwxdATziLAMc/hYEDfsZBBD9FAQM/U0BMv1VATf9PwEo/TYBIv0sAhz9IwMX/R4EE/0ZBxH9BQAB/aimp/3////9/////XV0df0AAAD9EQkR/BEK'
'~$b64_ico += 'E/wPCBX8DwoY/A8KG/wPCx78Dgse/Q4LHP0OChn8EAwX/RQQGvwRDRj9DgoW/A4KF/wOChf9DwkW/Q8JFP0PCBH8EAgP/BMLEP0AAAD9SUdI/fPz8/3////91NPS/RIQEf0MBgn9EwgQ/RMHEvwXBhT8Fwsa/QSD2P0Aj//9AYb4/QGD+/wBgPv8AXf7+gFr//8BMZywAAAAAAB//wIAAAAAfwA/BAAAAABvAERZaAFC/x0EEvoVBQ79EAUK/TADHv1RATb9PAEn/TICIP0pAhr9IwMW/RsDEv0bBxP9AgAA/XFsb/3////9/////YaEhf0AAAD9FAsT/REJE/wPCRb8Dwsb/A8MIfwPDSf9Dg4r/Q0OKv0ODSf9Dgwh/A4KHP0NCRn9Dgoc/A4L'
'~$b64_ico += 'Hv0ODCD8Dwwg/A8LHvwPChr9EAoW/RAIEvwPBw79FAwR/QAAAP1WVFX9/Pz7/f////2fnZ39AAAA/BIJD/wRBg/8EwgW/RcACP0PM1f9AJn//QGH+fwBiPr9AYj7/QGA+f0BeP/9AUrJ9wYAFCYAAAEAAAAAAn8AfwIAAAAAewFNtGMCPv4TBQz6EwYM/RgFD/1DASv9OgIl/S8CHv0nAxn9IQMV/RsDEv0ZBhH9DAIG/SslKP3w8PD9/////bOysv0DAAH9EwoR/RIJFP0RChf9EAsd/Q8NJP0ODi39DRA2/QwQOf0LETr9DQ8z/Q4OKv0PDSX9Dwwj/A4MJPwODSf9Dg4q/A4PLP0ODSr9Dwwk/Q8KHP0QCRb8DwgR/BAID/0TCxD9AAAA/YiF'
'~$b64_ico += 'h/3////9///9/UxKS/0CAAD8EwoR/BEGD/0UCBX9FQIK/QZzvf0Alv/9AYr4/QGI+/wBhvv9AYD/+QFo+P8CFll9AAAAAAA/fwQAAAAAdABKGHsBTvFTAjT/EAUK/BEGC/0sAxz9OQEk/SoCGv0kAxf8HgMU/RsEEf0WBA79FgcP/AEAAP2lo6T9/////ujo6P4jHiL9CQMJ/RMLFf0RCRb9EQsc/RANJP0PDi39DBE6/QgTSv0FGmH9BhRR/QoTQ/0NEDb9Dg4r/A4OKvwNDiz8DQ80/QwQOf0METv9DBE6/Q4PMv0PDCb9EAsd/RAJFf0QCBH9EQkP/A8IDP0KBwn9y8vL/f////3Ozs39CwgK/Q4GC/wQBw78EQgS/BQABv0PLk39AJv//QGL'
'~$b64_ico += '+vwBivv8AYj7/AGC+voAef//Ai+IywAAAAIA//8BAAAAAIUAVlCCAFL/SQMt+g0GCP0XBQ/9MQIe/SgCGv0hAxb9HAMS/RgEEP0VBA39FQcO/QcBBPw1LzL99vb2/f////13dXb9AAAA/RQMFvwQCBX9Egob/REMIf0QDiv9DRE4/AkTSv0CIXr9AXXl/QEjh/0GFFf9ChJD/Q0QNvwOEDT8DRE4/AoSQvwGFVX9BRlm/QcTUv0LE0P9DhAz/Q8MJf0QChv9EAkV/BAIEfwTCxL9AQAB/UlGSP38/Pz9/////V5bXP0AAAD8EgoP/A8GDfwQBxD8EgQM/AV8yf0Amv/9AY/5/QGM+/0Bh/j9AYX//gJCqPoGAAAmAAICAAAAAACNAV2LhABT/0MC'
'~$b64_ico += 'KfkMBgj8HwQU/CgCGf0eAxT9GQQR/RYEDv0TBAz9EQUL/RQJDvwAAAD9kY+Q/f////7g3+D9FxIY/Q0GD/0RChb9EQoa/RIMIP0RDin9DxA2/QsWSP0EEmP9AUS5/QGi//0BScX9AhRz/QgYVv0MFEX9DRNB/QsUSP0GEVf8ATGW/QF35v0BGYL9Bxdb/QwTQ/0ODzD9EAwi/BAKGvwQCRX9DwgS/BEJEv0DAQL9ubm5/f////2/v7/9BQMD/Q4HC/wOBgv8DgkQ/BAAAP0KSXD9AKT//QGQ9/0Bjvv9AYr5/QCK//oCW8//BQANXwAAAAAAAAAAjwFcuX4AT/9EAin6EAUK/SEEFf0fAxT9GAQP/RQEDf0RBQv9EAUK/Q8FCvwMAwf9EAsN/dfW'
'~$b64_ico += '1/7////+i4qM/QAAAf0TDRr9EAob/RAMIf0QDSj9Dw8z/Q0TQf0IGFr9AhiG/QFy5/0Bpv/9AXjs/QAcmPwEGmz9ChdV/QsWUP0JGVr9AxV2/QFVzf0Bqf/9AUTF/QIVef0IGFb9DRI9/Q8OLPwPCyL9EAsd/Q8JGPwSDBj9AAAD/VhWWf3////99/f3/TEuL/0DAAH8DggL/A0HDP0NAgX9DBsq/QGe9f0AmP39AY/6/QGL+v0Bjf/5AWvp/wUILZYAAAAA/wC2B48AWtl1AEj/SQIs+xQFDP0dBBP9GAQP/RMEDf0QBQv9DgUJ/Q4FCf0PBwv8AgAA/Tk1N/34+Pj++vr6/kA+Rf0DAQ79EQ0g/A8MJP0PDir8DxAz/A4SP/0KFlD9BBhv/QEw'
'~$b64_ico += 'sv0Am/z9AKT7/QCl//0AO8T9ARmC/AYaav0JGWH9BRxv/QEcmv0AgO79AK3//QGE8f0AH6X9BBtv/QsVTf0NEDr9Dg4s/A4NKP0PDCL9Dwsd/QkFFPwXFB394ODh/fz8/P5tbGz9AAAA/Q4KDP0LBgn9DAYL/QwDBf0Dhsj9AKL//QGR+f0Bjfr9AYv/+gF39v8FEj7AAAAAALYAfxySAF3tbgBD/0wCL/wVBA79GQUR/RMEDP0QBQv9DwcL/Q8IC/wPBwr9EgwO/AECAvx4dnf9/////u3t7f4YFiX9DQsi/RAQK/wOETP9DhM8/QwURf0LGFH9Bx5p/QIZkP0BXtr9Cbv//RCy+f0Wwv/9CnHn/QAbo/wEIYD8Bh53/AEbh/0CNL/9C6z8/Qmx'
'~$b64_ico += '+v0Htf/9AE3W/QIakf0HHGb9ChZO/QwUQfwNEjn9DRAx/Q4PK/0SECb8AgEO/LSztv3////+t7e3/QICAv0PCgz8DQgK/A0KDvwLAAD8BWaU/QCr//0Bkvj9AY/7/QGM/fsBf/v/BRdF2gAAAAm7AHwtmgFi9mgBQP9VATX8FgQO/RQFDvwRBQv9CwMG/AAAAPwAAAD8AAAA/QEAAPwAAAD8PTs9/YB9gv1bWmP9AAAY/QUGJ/0ICjL9Cw49/QkQTf0GE179BBVv/QAbjv0AH7f9Gpn0/S/H/f00uPv9QMv7/Tez+f0BLsX9ASKX/AMjjv0AG6H9FGDc/TfN//0zwfr9LMj8/RiY9f0AHLj9ABiL/QQTbP0HEVn9CQ9K/QsMPf0ICS/9Bgco/QAA'
'~$b64_ico += 'Ev07OkX9fn2A/VtaW/0AAAD9AAAA/QAAAP0AAAD9BwAA/AdKZ/0Ar//9AZT4/QGO+/0Bivz8AIL7/wgXQewJAAAbuQB4N6EBZ/xgAT39WAE5/RsEEf0RBQv8DAQH/BQOEP06Nzj9OTc4/Tk3OP05Nzj9Ojg5/TAuL/0oJi39Li08/Ts8U/0wOl79HDVr/Qg0ff0DNZH9ATyo/QNCuP0LQsn9GF7k/U7P/P1Uxvr9InH5/WbW+/114/39H1/j/QEftf0EKqf9AB+7/TyX8P1k5f39QKn6/Uu8+v1O1/39HGvo/QtByP0CQLb9ATii/QM0j/0FMYD9GzVu/S44Xf06PFX9MTA//SclKv0rKSr9OTg5/Tg3N/04Nzf9ODg6/RAICPwFMUX9ArD//QGW'
'~$b64_ico += '+f0Bjfv9AYf9/AGA9/8MFTr2EQAALbQAcjqpAGz+YAE9/VgBOP0jBBb9DwcK/QMAAPw4NTb9/Pz7/fr6+f36+vr9+/v7/fv7+/39/f39/////f////3u9fr9wN/7/WK8+/0Jov39AKP//QCx//0Xwf/9Qc7//V/Z/f2B6fz9Y7D4/QEw8f2Byvr9uPv8/W6s9v0AJc/9Aiy8/QY10/2Bzvr9oPj8/S1v9f06e/f9ivD8/WHZ/P1Dzf39FL39/QCu//0Cn//9AZ79/VC2/P243Pv96fP6/fz8/P3////9/////fv7+/36+vr9+vn5/fz8/P02LCr9AB0r/QSs//0Blvv9Aoz6/QCI//0Cee3+Ewwt+xIABDauAG85twB2/WYBQP1QATT9LwMe/Q0I'
'~$b64_ico += 'Cf0CAAD8Ozg5/f////3////9/////f////3////9/////f////3////9/////c/t//1ryf/9Ca7//QC1//0Uyv/9S9z9/YDt/P2W5/r9u/f9/Ul78f0AHOL9apb0/er//P3O6vz9Fknk/QAizf0yYOf90/n9/cHw/P0dVe/9CTbm/bbk/P22/f/9guv//U3b//0Sxf/9ALD//QOt//1MwP/9vef//fj///3////9/////v////7////9/////f////3////9OTEv/QAXJP0Epvz9AZL8/QGI+f0Aif/9BWjW/RkCHv0VBBo6qgBqMMMBfvd6AU7/RwEu/DsCJ/0OBgn9CAME/B8bHP19e3z9fHp7/Xx6ev18env9fXt8/XZ1d/1xcHb9dHWE/XqA'
'~$b64_ico += 'lv1meaL9OGuy/QhlyP0Ba9X9HXvh/UCK6v1WjfH9yOb8/eX1/f0UP+D9ACbQ/StX6f3z9/z9///8/WeJ8v0AGd79fJry/f///f3C1vr9BjXe/QAnzP1CYtz9dZfm/VeJ3v08gNb9GXPO/QNmw/0GXbL9LmWl/V5ymv14fZL9eXmG/XJwd/1zcXT9e3p7/Xt6ev17enr9e3t8/R4VFP0DHCv9Apz8/QGN/P0ChPj9AIX//AxNq/0gABL7FwkqNp8AZyDDAYDwnQFn/0IBKfxDASz9EwQM/AwFCfwIAgX9AAAA/QAAAPwAAAD9AAAA/AAAAPwVEhb9LSwz/RwcLv0AACD9AAc1/QMNSP0GE2T9AxiC/QAamf0AH679ABXE/Vx35/2Lnuv9ACDB/QQu'
'~$b64_ico += 'uv0AK9X9wMz6/f//+/6+zfr9AC3v/b/M+P7///3+k6n1/QAgyf0FK7D9AB6n/QAVoP0AFZX9ABKD/QMRb/0JEFz9Cw1J/AgINv0DBCr9AAAY/RAPIf0tKzL9Hx0f/QAAAP0AAAD9AAAA/QAAAP0FAAD9BiU7/ACV//0Bhfr9AXv4/QB8//wZKXL/IgAP9BcLLyt/AEwKwgF/3McBhP9PATH8QAEp/CIDFvwKBQf8CgYH/B8HFf0WCBD8DAoK/RIOD/wEBAT8gH6A/f////3S0tL9Dg8l/RATM/0PFj/9DBhK/QocWv0JIGn9ByJ4/QUnjv0AIKD9AB+j/QIkl/0FKaD9AB29/WqF6/3////+8fT6/kh3+P3n6/v+///9/k9x5v0AHbP9BiKP/Qgg'
'~$b64_ico += 'fP0LIHT9Cx1o/QwcXf0OGlL9DRdH/Q4VPv0PEjT9FRQu/QMDEv2RkZX9/////sC/wP0FBAX9DwsM/Q0JCv0MCg39CQEB/QUuUfwAjf/9AXn4/QB4/f0Ea/L8JQo7/x4BFukVCh8YAAAAAMABfsHkAZf/hwFW+jQBH/0yAh/9DwUJ/QMFAvw6AyX9LwMe/QIFAfwOCQv9AAAA/EpISfz////+8PDw/iUkMv0GBh/9DxEu/A0RNv0NE0D9DBdK/QsYU/0KGl39Ch1n/AkdaP0IHm/9BiGC/QAfov0cRNf98fP8/v//+/7W3/v++/v7/vDz/f4ZQdD9AB+Y/Qgedf0LGWD9DBdW/QwVTP0NFEP9DhM9/Q8RNf0PDy79Dg0l/A8NIP0EAg79urm7/v//'
'~$b64_ico += '//6Mi4v9AAAA/QwJCv0JBQb9CQYK/QgAAP0EPHP9AIL//QFv9P0Adv/9GES5+yoAHf8ZAxnZHwAfCAAAAADCAX2Y5QGW/88BiPlFASr9MgEf/RoEEP0ABQD9RgQu/VwDPf0ABAD8DgcK/AUBAv0cGBn96enp/f////5dXGP9AAAN/REQJfwODin9DhAw/Q4RNf0NEzz9DhRC/Q0WR/0NFkn9DRhT/QobaP0FIon8AB67/a689P3///z++fn6/v///f68x/T+ACG4/QUghP0LGF39DhVL/Q4TQ/0PEjz9DhA0/Q8PLfwPDif8Dgwi/Q8MHf0HBBH9IB4m/ezs7P7////+VFNT/QAAAP0MCAr9CQQG/QoGCv0JAAD9A0ug/QF3//0Bavj9Amn6/TEU'
'~$b64_ico += 'bPokARn/GgIXwAAAAAAAAAAAwwB8XuEBkv/tAZv6oQFn/SYBF/0nAhn9BAUC/TcEI/2bAWL9AAQA/QwFCPwMCAn8AAAA/ayqq/7////+srGz/QEAB/0PDRz9DQse/A4OJPwPDif9Dw8r/Q8QMP0QETT9EBI3/Q4UQf0MGFb9Ch92/AAaofxUc+H9/////vP0+f7////+e5Ll/QAWn/0MHWz9DhVM/Q8SPf0QEDX9EA8v/Q8OKf0PDST9Dwse/Q4KGf0RDRn8AAAB/WRjZv3////+6enp/hsYGf0FAQP9DAYI/QsFCP0LBAb9CAQH/QJc0/0Bbv/8AGv//Ro9uf06ADr5HAQY/xsDFZcAAAAAAAAAAKoAbyfaAY365gGU/vMBnP1rAUP9GgIQ/RcE'
'~$b64_ico += 'Dv0UBAz9yQGC/SQDF/0EBQP8DgkL/QAAAP1TUFH9/////vf29v42NDj9AwIJ/Q8NGPwOCxn8Dwwc/A8NH/0QDSL8EQ0l/REPK/0QETX9DRVH/QoaYv0CH4j9DDK//eLm+f79/fv+/f3//jtbzf0AFob9DRpa/Q8TQP0QEDL9EQ4q/BENJP0QDB/9Dwsb/Q8LGP0OCRP9DgkR/QUEBvzDw8P+/////qSjo/0AAAD9DwgL/Q0GCP0MBgr9CwIB/QgVMP0BZvn9AGf//QVb6/0+CmH9LgIv+RkDE/8ZAhRjAAAAAP8A/wEAAAAC1QGLzfQBnv/yAZv76wGX/UMCKv0WAg39AQQB/bcCdf2EAlX9AAUA/A8GCvwKBQf9CggJ/c3Nzf7////+srKy/QAA'
'~$b64_ico += 'APwPCxL8DQkS/A4KFPwPChf8EAsZ/BEMHP0RDSH9EQ8s/Q8SO/0MFk/9Ch9w/AAXnvyRoub+/////tzh9v4LL679Axlx/Q0VTP0PEDb9EQ4p/BIMIf0RCxz9EAsY/Q8JFPwOCRH8EQwS/AAAAP1QTVD9/f39/vz8/P5EQEL9AwAB/RAJDP0OBgr9DgYN/Q0AAP0GL3n9AWT//QBj//0sIob9SQBE/R8EHf0XAhH7FwARLAAAAAD/AH8EAAAAAM8BhIH9AaP/8wGa+f8Bov3dApH9MQIf/QAEAP1qA0T96gGW/Q8FCv0KBgb8EAoM/AAAAP1UUVL9/////v////1hYGL9AAAA/RENEvwNCA78DwkQ/RAJEvwQChX9EQsb/RENI/wQEDH9DRNB/Qwa'
'~$b64_ico += 'XPwAFXz8NVK9/f////2ls+T+ABSK/Q0aXv0OEkH9EQ8u/RINIvwSCxr9EAoV/Q8JEv0PCQ/8DwkO/AsIC/wLCQr8z8/P/v////66urr9BAIC/REHDP0RBgz9EAUL/RAFCv0PBAv9A0rQ/QBm//0bNqn9UABC/TwEPPsXAxD/GAMS1wAAAAUAAAAA/wB/AgAAAACrAGor6wGV+foBn/31AZv9/wGn/dUBi/0jAxb9EQQK/fcBoP17A0/9AAYA/REHC/wOCQr8AQAA/ayqq/3////+8PDv/TMyMv0AAAD8EQwQ/A0IDfwOCA/8DwkR/BELFvwRDB38EQ4o/Q8RNP0NFUf8CBph/QEagv3T2O79Y3W8/QANaP0PGE39DxA2/RENJ/0RCxz9EAoW/BAJ'
'~$b64_ico += 'Ef0PCA78DggN/BELD/wAAAD8jIuM/f////75+fn+Pzo8/QYBA/0VCA/9EwUN/RMGEf0TAAD9DB1T/QBi//0SQ8P9SAM7/VQCSf0lAx35GQMR/xgDEZIAAAAAAAAABAAAAAD/AH8CAAAAANgBiLv/Aab/+QGh+vYBnP3/Aab93AGO/R0EEv13A0z9+wGk/R8FFP0IBwX9EAkL/AkFBv0aGBn939/f/f////7f3t/9JSQk/QAAAP0RDBD9DQgM/Q4IDvwOCRL8EAoY/RAMIP0QDyr8DhI2/A0WSPwJGFz9IzZ+/RMncv0JFE/9DxM9/REPLP0RDB/9EQoX/RAKEv0PCA/8DggM/BEMD/wAAAD8W1pa/fz8/P7////+kY2P/QIAAP0XCBD9FQUO/RYE'
'~$b64_ico += 'D/0WBBD9FwIH/QFM2/0NSNH9QgU5/VkBRP1BAzT9FQMO/BoDEv4VAAw8AAAAAAAAAAMAAAAA/wCqAwAAAAC6AHZS+AKg//sBofv5AaD99gGe/f8BpP3hAZD9SAIu/toCj/2uAnD9AAYA/RAHCv0PCgv9AgAA/Tk3N/3y8vL9/////t3c3P4vLy/9AAAA/Q8LDvwPCg78DgkO/A8KE/0QCxn8EA0h/BAPKvwPEjX8BAs3/AABM/wACDf8EBQ8/RAQLv0RDSP8EQsZ/BAKE/0OCA/9DwoO/RALDvwAAAD8UVBQ/fX19f7////+yMbH/REJC/0VBg79GAUR/RkEEf0aBRb9HgAA/Qksgf0OSNb9QgU2/VMBO/1aA0X9HgMU+hgDEP8YAw/QAAAABAAA'
'~$b64_ico += 'AAEAAAAAAAAAAAAAAAD/AP8BMwAABdcDjNH/Aab++gGh+voBoP31AZz9/wGj/egBlv2vAm79/wGi/WAEP/0ABwD9EQcL/RELDP0AAAD9S0lJ/fT09P7////+7Ozs/VhYWP0AAAD9BQIE/BEMEPwQCxD9DwoT/RALGf0RDiH9CQki/UREWPxvb4D9U1Rn/Q0LJv0SDiP9EQwb/RAKFPwQChH8EgwR/QcDBv0AAAD9Z2Zm/ff39/7////+3dvc/SUdIP0RAgn9HAcU/RwEE/0eBRf9IQAK/RgWQ/0WO7L9QQQx/VEBNv1kAkn9LwMf/RMDDfobAxL/GAQOagAAAAAAAAADAAAAAAAAAAAAAAAA/wCqAwAAAACyAnJX9QOg//0Bofr5AaD9+QKg/fQC'
'~$b64_ico += 'nf31AZ798QGb/esBlv3mAZb9MAUf/QQHA/0QBwv9EQwM/QAAAP1FQ0T96Ojo/v////7////+oKCg/SIiIv0AAAD9BQAE/BALEPwTDhb9FREd/QAAC/2hoaX+/////svKzP0GAxP9FA8d/RMOGP0RDBL8CAMH/AAAAPwaGhr9n5+f/f////7////+29ra/S4lKP0PAAb9HwcW/R8EFf0iBBj9JgMW/SQJJv0iIW/9RQQ0/VABNP1oAkn9QQEr/REEC/saBBH+FwMP4xIAEg4AAAABAAAAAQAAAAAAAAAAAAAAAAAAAAD/AH8CAAAAAssDhcf/A6v/+gCg+vkBof33AZ798gGc/e8Bmf3qAZX98gGc/c0Bhv0WBg/9CQcG/RAIC/0SDA39AQAA/Ssp'
'~$b64_ico += 'Kf3Ix8f9/////v////7q6ur9iYmJ/SsqK/wBAAH8AAAA/QYCCf0AAAP9l5eZ/fz8/P68vL7+BQIK/AcDC/wAAAD8AAAA/R8eH/15eXn94+Pj/v////7////9wL6+/SUcHv0QAAj9IQgY/SAEFv0lBBr9KgQc/S8DH/00Cj39RwEy/VEANf1qAkn9UAIz/RIECv0YBA/6GQQQ/xUED3UAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAqgBVAwAAAACeAGQ95Aia/v8DqPr5AJ/8+AGe/fUBnf3yApz97wKb/ecClv31AZ/9uAJ4/Q4GCf0KCAf9EQgL/REMDf0FAAH9DQoK/YeGhv3y8vL+/////v////3y8vH9tbW1/XJxcv1CQEL9AQEA/ZmZ'
'~$b64_ico += 'mf3////+wMDA/gIAA/00Mjb8aGdo/aampf7o6Oj+/////v////7z8/P+h4KD/RQGC/0VAAz9IgcY/SMEF/0oBBv9LQMf/TQDIv09Aiv9SQEx/VQCOv1yAkv9VgI3/RMEC/0WBA77FwQP/hUDDt4XAAALAAAAAQAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACqAKoDAAAAALMDc5j9Da///QKj+fkBn/34Ap799QKe/fECnP3tApr95gKU/fYBnv2wAnP9DAYJ/QkIBv0SCQz9EAsM/A0ICfwAAAD8Mi8w/aOiov3x8fL9/////v////3////98PDv/QoICf2WlZb9/////sHBwf0AAAD9y8rK/f////3////+/////vLy8v6npaX9OTAz/QgA'
'~$b64_ico += 'AP0bBRL9IQYX/SMEGP0qBBz9LgMg/DUDJf0/Air9RwIy/VkCPf12AU39UgI0/REECv0VBA39FAQM+hgED/8XAg5YAAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wD/Af8AfwJmACIPvwh93f8Stf75AZ/7+QGf/fcBn/30AZ398AKb/e4Cmv3mAZT99wGg/bcCev0VBg/9BQgC/RMIDP0PCQr8Eg0O/AYBAv0AAAD9Lisr/X59ff3DwsP98fHx/fLx8P0NCAn9lpWV/f////7AwcD9AAAA/dDOz/309PT9w8LC/YJ9fv00Ky79CQAB/REAB/0fCBb9IQUW/SUEGf0rBB39MgMh/TgCJvxAAi39SQIz/V8BQP1xAUr9QgMp/Q0E'
'~$b64_ico += 'B/0UBAz9DwQJ+iUEGP8XBA+1AAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACqAFUDAAAAAH8ARULMDY3+/xu7+vgCn/z5AKD99wKf/fUCnv3xApv97wKa/ecClv33AZ/9zQKI/SwGIP0ACAD9EQgL/A8IC/wQCwv8EQwM/QcCA/0AAAD9CAQF/CgkJP1HRET9BAIC/ZiXmP3////+wcDB/QMAAf08Nzj9LSYo/QwDB/0EAAD9DwAH/R0IE/0fBxX9IAUW/SYFGv0sBB39MwMi/ToCJ/1BAi39UAI4/WgBRf1iAj/9JwMY/QsEBv0VBAz9BAUC+0ADKfwxAyDvBwAAIAAAAAEAAAACAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAAgQBLet0Vnf//I8L59wei/fkAn/35A6H99gKe/fICnf3vApr96QGW/fYCnv3pA5r9WwdB/QAHAP0IBwX9EQgM/A4JCvwPCgv8EgwN/A8KCvwIAwT9BgEB/QAAAP2ZmZn9/////sDAwP4EAAL9CAAC/AwCBv0VCA79GQoS/RsIE/0dBRP9IAQV/SUEGf0pBBz9MgMh/ToDJ/1FAjD9WQI8/V8BP/09Ayf9EQQJ/Q4FCP0NBQj8AgUA/WUDRPlcAz3/CAICWgAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfwA/BAAAAACBAEum4xql//8u'
'~$b64_ico += 'x/n5EKn9+gCg/fkBov33A6D99AKc/fIBm/3uApj98gGb/f8Dqf2jB3T9HggY/QAGAPwMBwj8DwgM/A0ICfwNCAn8DwoK/RMOD/0AAAD9mpmZ/f////7CwsH9BQAC/RMLDvwTCA38FAcN/RcGEP0bBRL9HgUV/SMEF/0oBBv9MQMg/TwCKP1HAjL9SwIz/ToDJv0ZBA79CgUF/QoFBf0CBQD9GwQR/ZYBZPmNAl7/CgMFjwAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH/AH8CAAAACHgBR77gHaX//zbN+fgjtf36BaT9+QCf/fkCof33AqD99gKf/fICnP3xAZr9/wGp/eYJ'
'~$b64_ico += 'ov1rDFD9CwcJ/QAFAP0MBwj8DwgL/A0ICvwPCwz8AAAA/ZmZmf3////9wcHB/QYAAv0RBwv8EgYM/BQFDf0YBRD9HAUT/SIFF/0oBBv9MAMg/TUDI/0yAyH9JQMX/REECf0CBAD9AAUA/QMFAv0eBBP9aANF/dMBjfmiAmv/EgIJtQAAAAIAAAADAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfwAAAgEAAQAfAA8QbwJDydgen///PNT4+DnD/foYsf36AKL9+gCi/foDo/34AqH99wKf/fQCnf39AaH9/waz/c4PmP1ZDUX9CQYI/QAFAPwJBwb8DwgL/AoFB/wkISH8Ozc4/Swo'
'~$b64_ico += 'Kv0MBQj9EAYL/RIGDP0RBQv8EgUM/BUFDvwXBQ/9FQQN/REECv0HBAT9AAQA/QAFAP0GBAP9GwQS/UQDLf2CAlX9vQB9/eoAm/mcAWb/HAMPyAAAAA3/AAABAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AAACAAAAADMAGRRgATfExxuR//870/n6Rs79+TfE/fsSsP37AKL9+gCh/foDo/36A6P9+QOj/fcBov3/BKz9/w+5/coVmP1fDUn9EAUO/QADAP0ABQD8BQAC/AUAAfwIAAT8DwYL/REFDP0YBRD9HwQU/SIEF/wjBRj8IgQX/SMEGP0nAxr9NAMi/UYD'
'~$b64_ico += 'Lv1iAkD9gQJU/aUBav2/AHn9xwB9/dUAjPiLAlv/HwIRygwADBUBAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8AfwIAAAAAPwAVDE0AKbGmFnj//zXK+v9E1fv4SdH9+jbE/foTrv36AqT9+gCk/fsDp/37BKf9+AOk/fcDov3/CrH9/xO8/dwYpP2ED2X9LwYl/QMDA/0ABAD9AQUA/AsEB/wUBQ78GwQS/SIEF/0qBB39NAQk/UEDLP1NAjT9WwI//WsCSP17AlH9iwFY/ZIBW/2UAFr9qABq/MEEfvl2Akz/IAERvB4ADxEBAAAAAAAAAgAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfwAAAgAAAAB/f38COwAejXgNUv/hLbD//z7Y+fpDz/34RM39+zXE/fobtP37C6v9+wWn/foEp/36Baf9+Aan/fcHpv3/D7H9/xe+/foYtv3EFpP9eA5b/TcHKv0QBA38AgMB/AMCAf0LAgb9FAIM/R0CE/0oAhr9MgIg/TkBJv1DAC39UAAz/V8AO/2AAVD9uQp9+rUPgf5aBjv/HQEQnn8AVQYAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/wAAAQABAQAwABZZSwQt6qsdgP/8M8b6/zjQ+/o5yP34OMT9+i7A/fsguf37ErD9+gys/foLqv36Cqr9+A2r/fYQq/37E6/9/xe7/f8Zwv39Gbv93Bik/bEThf2IDmT9aAxM/VQJPf1IBzX9Sgc2/VQIPP1kCEj9egpW/Z8Mcf3TFJn75hir+p8Rcv87AyT0HwAMagIAAQAAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAFVAAADAAAAADcAHyAyABmrYgpD/74ekP//LMX6/yzM+v0qwv33Jr39+CO6/fkctv37FrL9+hKv/foPrv36EK79+RKv/fcSrv32FrD9+hi0/f8Yuv3/GcH9/xrE/f8bw/3/Gb39+hi3/fUZtP31GLT9/xe9/f8cy/v/HMT6wBaO/1oIO/8nABG7MQAWLgAAAAAAAAADAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAAAMAAAAAAQEBACcAEE0yABvJZQpE/7QYhf/uIrb9/yLI+f8e'
'~$b64_ico += 'w/v/G7r8+Rmz/fcWsf33FLD99xKw/fgTsP34ErD9+BWy/fkYs/32F7L99Bex/fQYsv30GLL99xaz/f8Wufz/GcH7/xrC+e0Yr/yuE37/Xwg+/y0AFtYoABJfAwACAAAAAAA/AAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAIAAAAA/wD/AikAEVYwABm/TwUy/4sPYv/BFIz/6Rip//8Zuvv/GMD6/xbA+/8Xvfz/Frr8/xW4/f8Vuf3/Frr9/xi8/P8Y'
'~$b64_ico += 'vfz/GcD7/xnA+v8ZvPvnGKr+vhWL/4cOXv9NBTD/LgAWzSwAFmd/AEwKAAAAAAAAAAEAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwAAAAAAAAAAAgACAC0AFDIpABOCNAAbyUkELPRpCEb/igxf/6YPdf+8EYX/zBGO/9MSlf7UFJf+0xOV/swUkP+9Eob/pxB1/4oMX/9pCUb/RwQs+DEAGtIoABGSLwAXQP8A/wEAAAAAAAAAAFUA'
'~$b64_ico += 'AAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVQBVAwAAAAEAAAAAAAAAAAMAAgAxABgpKAASXigAEZEtABa5MgAc2DkBH+w+ASP4QAIl+T0CI/g5ASDtMwAb2y4AFr8pABOaKQARaDQAGjG/AL8EAAAAAAAAAAAAAAAAPwA/BAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoAAAAgAAAAAABAAABACAAAAAAAAAAAQDEDgAAxA4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAD9/BAB//wIAAQEAAAAAAAAAAAAAAAAAAB+fCAA10CYDNNdTAC7ScwAu0pQAMtuyATPexgEy'
'~$b64_ico += '3tUBMd3iATDb7AEw2e8BL9bxASvS8AEpzuwBKMvlASrM2gEnyc0AIsC5ACK+oQAhvYEAIcJcAB+3OQANoRMAAAABAAAAAAAAAAAAAAAAAAAAAAAA/wMAAP8DAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAFUDAP//AQABAQAAAAAAAAAAAAAAABAAH7c5AC3TcAAy4KYANOPSADPi8QA16P4AN+7/ADjw/wA67/8AO+//ADvu/wA87v8AO+7/ADru/wE57v8BOe3/ADns/wA36v8BN+n/ATfo/wEz5f8AMN//ACvZ/wAo0v8AJc33ACTK5AAlzb8AJMWYAiTBYwAjtysAAH8EAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAD/AgAAqgMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAFUDAAEDAAAAAAAAAAAAFQAAIw4caWoGPLeqAkrW4wBS8f0AWP//AVv//wFZ+f8BVPT/AU/y/AFM8foBSPD6AEPu+wE97vsAOe38ATjv/AA57/wAO+/9ADzv/QA+7/0BPvD8ATzw/AE87/wBPvH8AT7z+wE+8voBO+76ADbq+wA04/4BMd//AS3d/wAq3P8BKdn/ASjP+AEnzdAAJceXAB29VgAXohYAAAAAAAAAAAAAAAAAVf8DAAB/AgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAH8CAAECAAAAAAAfAAAQEwIkWg4nebAHQ7fxA17w/wFr//8AcP//AHH9/QBz'
'~$b64_ico += '/fkBeP35AXn9+wF5/fwBePz9AXf8/QF1+/0Bdfv9AXH6/QFr+f0CYfj9AVP2/QFF9P0APfP9ADrz/QA79f0APvT9AT/z/QE/8/0BP/P9AT/0/QE/9P0BPfX8AUD1/QA/9fwBPPH7ADfp+QAv3PoBLNX/ASvY/wAr3f8AKdj/ACXM5wAlxqIDIbxNAABmCgAAAAAAAAAAAAD/AgAA/wIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAACAAEBAAAAAAAbAAAuGQcujg4meOAHS8v/Amb//wBu//8AbP/6AGv7+QFt+vwBbvv9AW76/QFy+/0BdPv9AXT7/QF2+v0Bd/v9AHj8/QF6+/0Bfvz9AYP8/QGH/P0Bhvv9AYL7/QF3+v0BZvr9AVP5/QFD9/0BPPf9AD33/QFA9v0BQff9AUH3/QFA'
'~$b64_ico += '9v0BP/X9AT/1/QBA9/0AQPn9AT/3/QE88vwBN+n7ATDd+QAq1PsAK9b/ACze/wAp0/8BJcnYASPAhwAbqy4AAAAAAAAAAAAA/wEAAKoDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAACAAAAAAABAQAdAAA8GwMjpxAgbPcHTdP/AWf//wBp//oAZvz6AWf6/AFq+/0Bbvv8AG/7/QFx+/0Acvv9AHX8/QF2/P0BePv9AX37/AF9/PwBffz9AX77/QGA+/0Bgfv9AYP7/QGE+/0AiPz9AI38/QGR+/0BkPz9Aof7/QJx+/0AVvr9AUT5/QFA+f0BQvn9AET5/QFF+P0BRfj9AUP4/QBB+P0BQvj9AUL5/QFD+/0BQ/r9ATvu/QEz4vwBLNj5ACrT+wEt2f8BLN3/ACfM9wAlxqsDI79AAAAAAAAAAAAAAP8BAACqAwAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAADAAAAAAABAwAjAA05IAAXrhQaYf0JR87/AGD//gBi'
'~$b64_ico += '//kAYPr8AWT6/QFo+/0Aafv9AG37/QFv+/0Acfv9AXL7/QB1+/0Bd/v9AXn7/QB7+/0Bf/z8AX/8/AGE+/0BhPv9AYT7/QGG+/0Bhvv9AYj7/QCJ+/0Aivz9AYz7/QGP/P0Bk/z9AZf8/QGW/P0Bhvv9AWr6/QFP+v0BQ/r9AUf7/QFL+/0BSvr9AUj5/QFG+v0BRvn9AUX5/QFG+f0BSPv9AUb7/QE/8/0BNuX9AS7Z+wAp0/kAK9T9AS/d/wEr0f4BJ8y2ACK+SwAAAAAAAAAAAAD/AgAAfwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAAAAAABAgAfBy8gJwAOnB4PRPwOPLz/AFv//ABd//oBXPj8AVz3/QJg+P0CZfn9A2n5/QJr+P0BbPj9AXD5/QFy+f0Bcfn9AXT5/QJ3+f0Befj9AXr4/QF8+P0Bfff9AYT5/QKH+f0Ah/r9AYf6/QGI+/0Bivv9AYz7/QGM'
'~$b64_ico += '+/0Bjvv9AZL8/QGS/P0Bkfv9AZP8/QGZ/P0BnPv9ApX7/QJ5+/0BWPv9AUn6/QFL+v0BUPv9AU36/QBL+v0BTPr9AEv6/QFK+v0BSPr9AUv7/QFL/P0BQ/P9ATnl/QAw2/wBLtj6AC7V/QAt3f8AKdb/ASXItwAjt0AAAAAAAAAAAAAA/wMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwAAAAAAM/8FJwAPcysDJOgbJI3/BEvx/QBY//kCVPn9AFj6/QBf//0AZv/9AGv//QBy//0Adf/9AHj//QB7//0Afv/9AIL//QCE//0Ahf/9AIr//QCM//0Aiv/9AI3//QCO//0AkP/9AI///QCM//0Aif39AIf6/QCI+P0Bi/f9AYz4/QGQ+v0Ck/z9AZT8/QCU+/0Alfz9AZj8/QGZ+/0Cm/v9AqD7/QGd+v0Cg/r9AV77/QFN+/0AT/v9AFH6/QFQ+/0AUPv9AU/6/QFP+/0BTfr9AUv5/QFN'
'~$b64_ico += '+/0BTv39AUb1/QE35v0BMNz9AS/a+gAs2PsBLd3/ASvQ/wAlx6IAGaUoAAAAAAAAAQAAAKoDAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAEAAQEAJAQoOCsA'
'~$b64_ico += 'C8YlDkn/CzXN/wBR//kAUv/9AFX//QBW//0FV/b9E1Lh/R1Nzf0kR7v9KUGr/Ss6nf0rNJD9KjOG/Soyff0nMXX9IzNy/SA0c/0bOHT9Fjt5/RJDhv0PTpL9DFyg/QhnsP0FdMX9BYTe/QGP8/0BlP39AJr//QCb//0Amv/9AJf//QCS+/0Bkfj9AZT4/QCX+v0BmPv9AJv7/QGb+/0Bm/v9AZ77/QGk+/0BoPv9AYT7/QFe+/0BTvr9AVP6/QFV+v0BVPv9AVT7/QFT+v0BUfr9AVH6/QFP+v0BUPz9AU77/QFE8f0BNeP9ATDc/QEx2/oBMNj8AS/g/wAn0O8AI8B6AAAqBgAAAAAAAP8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMAAAAAAP//ATIAGH40ABj4Fx+I/wBH//oASv/8EUDl/TM1x/1NJaX9YBiE/WwMa/1xA1f9cABJ/W4AQf1qADz9YgA3/VoAM/1SADH9TAAu/UUAKf1AACP9PAAg/TcAHP0wABf9LAAT/SgA'
'~$b64_ico += 'EP0jAA79HgAP/RsFFf0VCx79DxYt/Q0pRP0JP2f9B1eP/QRztP0DjN/9A5/7/QKn//0Bpf/9AJ3//QCY+v0Al/f9AJv5/QGf+v0Bn/v9AZ/7/QGi/P0Bqvv9AaT7/QF++/0BWPr9AFP7/QFZ+v0BWfr9AFn6/QFZ+/0BVvv9AFT6/QFS+v0BUvr9AVP8/QFO+f0BPuv9ATLg/QAy3P0BMtv5AS3Z/gAt3v8BKNHIAx+3QAAAAAAAAP8BAAD/AgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAAAACsHOiMxAAq7Kgkx/wcxx/0MPvz6RCrD/XUUj/2UBW/9ngBe/ZoAWv2SAFn9igBY/YAAV/13Alf9bwNU/WkEUP1jBEz9XQRJ/VMFQv1MBT/9RwU7/UAFM/w7BjD9Nwcv/TEHK/0tCCj9KQcl/SUHIv0hBx/9HgYb/RoEFP0XAg/9FAAJ/REAAf0PAAD9DQEF/QsLFv0JJjn9CEhq/Qdvpf0Hk9v9Baj9/QOt//0AqP/9AKH8/QCd+P0BoPj9AaP7/QGj'
'~$b64_ico += '+/0Bpvv9Aa38/QGe/P0Acvv9AFn7/QFd+/0AXvr9AVz7/QFb+/0BWvv9AVj6/QFW+v0BVPv9AVX7/QFU/P0BSfX9ADjm/QEy3/0AM938ATHa+QEy3v8BK9H8ASXCggAAAAUAAAAAAAD/AwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAABAAAAAwAAAAAxAyRNLgAO5RsRV/8hLtP6Yh68/J4FeP23AGv9sQBs/aYAb/2dAm79mAJr/ZMCZ/2OAmH9iQFc/YMCWv15Alb9cQFQ/WsCTP1kAkj9WwNC/VACPP1JAjj9RAQ0/D0DL/05BCv9NAUo/TAFJf0rBSH9JgQe/SIFG/0eBRj9GwYW/RcHFf0TCBT9EQgU/RAJE/0OBxD9DAQK/QsAAvwLAAD8CwAA/QsLEv0MLED9C1eC/QmKwv0IqvT9BbX//QGt//0ApPv9AKP3/QGl+v0Bpvv9Aaz8/QGr+/0Bj/v9AWj7/QBd+/0BYvv9AV/6/QFf+/0BX/v9AFz7/QBa+/0AWfr9AFX6/QFW/P0BUvn9AUHs/QA24v0BN9/9ATbc+gEx'
'~$b64_ico += '2vsBMN//ACjKwwAdqysAAAAAAAD/AwAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAAAAAAALgIbeSMDFf8lEGT/Zhay+bYEhv3GAHD9uQB2/bEBev2vAXn9qwF1/acCcf2jAW79ngFq/ZYBZf2PAWD9hgFa/YEBV/19AVX9dgFT/XAC'
'~$b64_ico += 'UP1tAk79ZgJL/V0DRv1ZBET9UAQ+/UcFNv1CBTL9OgUs/TEFJf0pBSD9IgUc/R0FGP0aBRX9FgYS/RMGEP0SBhD9EAYO/A4GDPwMBgz8DAcN/AoID/wKCA/8CgUK/QkAAv0LAAD9CwQJ/Q0fL/0TVnj9Eo/F/Q2x/P0EuP/9AK3//QCm+f0Apvn9Aaj7/QGu/P0Bo/v9AXr7/QFi+/0AZPr9AWX7/QFj+/0BYvv9AF/7/QFe+/0AW/r9AFn6/QBZ+v0BWPv9AUrz/QE65f0BOOH9ATfe/QA03PkBMuD/ASvS7QMhvVUAAAAAAAD/AQAA/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAAAXwBfCC4BHJkjAhv/TAth+6YIkvvMAHf9wQB+/bwChP29AYD9vAF8/bcBef2zAXj9rAFz/acBb/2kAW39pQFv/aoBcv2qAnL9pAJv/ZkCaP2JAl/9dAJR/WcCSv1gBEP9VAQ7/UsENv1HBDT9QAUv/T4FLf06BSr9NAQn/TAFJP0rBSD9IwUb/R0FFf0XBRH9FAYQ/REGDv0OBQz9DQYM/AwGCvwLBgr8CgUK/AsF'
'~$b64_ico += 'C/wLBwz9CggO/QsJD/0KBg79CwEG/QoAAP0LBAr9ESo9/RNnkf0RpeP9Cbz//QGz//0AqPn9Aaf4/QGr+/0Brfv9Ao77/QFr+/0BZvv9AWn7/QFm+/0BZPr9AWH6/QFg+v0AX/v9AWH7/AFc+/wBW/v9AVL2/QFA6f0AOeL9ADnh/QE03PkBMdv/AC/X/wEnyIgAAAACAAAAAAAAqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAAAAAEYAKhIpARi5KgIZ/3wDW/nKAYr8zACB/cMBiP3FAYb9xAGF/cIBhP2+AYL9uAF+/boBff3CAYL9yQKJ/b8Cg/2lAnH9gANW/VkDO/05BCb9IwQX/RYEDf0OBQf9CQUF/QgFBP0HBQT9BQUC/QcFBP0KBQb9DwUJ/RIFDP0VBA39FgMP/RgFEf0YBBH9FwQQ/RYFD/0UBg79EAUN/Q0FC/0MBgv9DAYK/QoGCfwKBQj8CwYK/QwHC/0LBgr9CgYL/QsGDPwLBw78DAkR/AsHD/wKAAT9CgAA/Q0PGv0UTGn9GJTG/Qy6//0BuP/9AKn6/QGo+f0Crvv9Ap/7/QJ4+/0Bafv9AW37/QFr'
'~$b64_ico += '+v0BZ/v9AWX6/QFl/P0BY/v9AWL7/AFe+v0BXfv9AVn6/QFE7f0AOOP9ADbi/AE13fsANdv7ATPi/wEmyasAAGoMAAAAAAAAqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwAAAAA/ACQcKQEZyS8CG/+VAmH50QCK/csAiP3NAYv9zwGL/c0Bi/3HAIb9xQGF/c4BjP3bAZX90AKO/aID'
'~$b64_ico += 'bv1mBEb9MQUh/RIFC/0DBQH9AgUA/QUFAf0KBQX9DQUI/Q0FCP0MBQf9DgUJ/RYFDv0dBRP9IQMW/SUDGP0jAxf9IAMV/RwDE/0YBBH9FwQP/RQEDf0SBAz8EQUM/RAFC/0OBQr9DQUK/QkDB/0HBAb9BgMF/QYEBf0HBQf9BgME/QkFCfwKBwr8CwYL/AsGC/wLBw38CwcN/AsID/wKCRH8CwQL/AoAAP0MBQz9FDpS/RWLu/0Muv/9Arf//QCo+v0Bqvn9Aqf7/QKF+/0Cbvv9AXD7/QFt+/0Ba/v9AWn7/QBm+/0BZPv9AWL6/QFg+/0BXfr9AVz6/QJJ8P0BO+b9ATvj/QE53v0BM9n4ATPh/wAryscAGKQfAAAAAAAA/wMAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAAAAAPQAjHSkCF9UvAhz/oQJo+doBkP3PAYv90wGN/dMBj/3RAY791AGP/eIBmP3mApv9vgOC/XMETP0sBBz9CQUF/QEFAP0HBgT9DwYI/RMFC/0TBQz9DwUJ/QoFBv0OBQj9GAUQ/SYDGv0vAyD9MQIh/S4CH/0pAxz9JAMY/R8EFP0bBBL9GQQR/RcEEP0WBA79EwQN/RIF'
'~$b64_ico += 'DP0RBQz9DwUL/RAIDP0EAAL9NTM0/cPDw/3AwMD9v8DA/cfHx/1xcXD9AQAA/A0JDPwKBgr8CwYK/AsHC/wLBwz9CwYM/QsGDPwLBw78DAkR/AsIEPwLAAP8DAIH/RM3S/0bjbz9EL3//QGz//0Ap/j9Aaj6/QGR+/0Bcvr9AW/6/QBv+/0BbPv9AWv7/QFp+/0BZ/v9AWX7/QFh+/0AX/r9AV/7/QJP9P0BPej9AD3k/QE64P0ANt34ADfk/wEv0NgAIrMlAAAAAAAAqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAADsIIh4qARnTLQMa/54CaPnaAJL91QGM/dkBkv3XAZD91wGN/eoBnP3sAqL9rQV4/VAFNf0RBgr9AgUA/QoGBv0SBgv9EwUL/RIFC/0RBgr9CwUH/QoFBf0VBAz9JwMa/TcDJv1AAiz9PAIo/TMCI/0rAx39JwMa/SMEF/0fAxX9HAMT/RkEEf0WBA/9FQQO/RIEDP0RBAz9EQUL/RAFC/0NBQr9DwgM/QEAAP1GRUb9/////f////3////9/////Z2dnP0AAAD8DgoM/AoGCfwKBgr8CgYK/AsGCv0LBgr9CwYL/AsHDfwLBgz8DAcO/AwI'
'~$b64_ico += 'EfwMCBH8CgAE/A0CCPwWPVb9GJvO/QvA//0Aq/39AKX3/QGb+v0Bdvr9AHD7/QBy+/0Bbvv9AW37/QFr+/0Bavv9AWX6/QBi+v0AYPr9AV/7/QFR9v0APur9AD7m/QA74/0BN974ATjk/wIy1t4AI7crAAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAA8ABgVKAEY0CgDFv+ZA2T62wGU/dcAkP3dAZP93gGS/fAC'
'~$b64_ico += 'oP3xA6T9qARz/T8FKv0HBQT9BgUD/RIFC/0VBQ39EgUL/RIFC/0SBQr9CwUH/QoFBv0cBBH9OQMm/U0CNP1KAjT9PwEr/TYBJP0vAh/9KgIc/SYDGf0jBBf9HwQU/RwDE/0ZBBD9FwQQ/RUEDv0SBA39EQUM/RAECv0PBQr9DgUK/Q0FCf0OCAv9AAAA/UNCQv37+/v9+Pj4/fX09P3////9lZWV/QAAAP0NCQz8CgYJ/AsGCfwKBgr8CwYK/QsGCvwLBgr8CwcL/AwGDPwMBg38CwYM/AwHDvwMCRL8DAcR/AkAAv0PBxD9HFp5/Rax7v0Dtv/9AKf4/QKg+v0Cgfv9AHP6/QF0+/0Bcfv9AW/7/QFu+v0Abfr8AWj7/QFm+/0BYvv9AWH7/QFT'
'~$b64_ico += '9v0AQOv9AUHq/QE95f0BON75ATvk/wIz1+IGJbQpAAAAAABVqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAABNgAkDioCGb4jAxX/jQNd+dwAlf3YAZD93gGS/ekBmP36Aqr9wAaI/UkGMf0IBQT9CgUF/RYFDf0VBQz9EgUK/REFCv0TBgz9DQYI/QsFBf0gBBT9RgIt/VgCOv1QATf9QgEu/TwCJ/01AiP9LwIf/SkDG/0mAxn9IgMW/R8E'
'~$b64_ico += 'Ff0cBBP9GQQR/RYED/0UBA79EwQN/RIFDP0QBQv9DwUL/Q4FCf0OBQr9DQUJ/Q4IC/0AAAD9Q0JD/f39/f35+vr99vf2/f////2Wlpb9AAAA/Q0JC/0KBgj9CgYJ/QsGCv0LBgn9CwYK/AsGCvwLBgr8CwYK/AsGC/wLBgv8DAYN/QwGDf0MBg78DQkS/AwGEPwMAAH8Exwr/RiBrP0Muf/9AK7//QKi9/0Chvv9AXX7/QF3/P0BdPv9AXL6/QFy/PwBbfv9AWv7/QFo+/0BZPr9AWX7/QFZ+P0BRPD9AULq/QE/5v0BPuH6AT/o/wEz1t8GIbsmAAAAAAAAqgMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABAAAAAlUAAAMvAhyyIAIS/3MCSvrcAZT92ACR/d8Bkv33AaP94gOd/WsFSv0PBQf9CwUF/RgFD/0WBQ79EwUM/RMFC/0UBAz9EAUJ/QkFBf0fBRT9UQM0/WQAQf1aAT39SgIy/T8BK/06ASb9NQIi/S8DH/0rAxz9JQMZ/SADFv0eAxX9GwQS/RgEEP0WBQ/9FQQO/RMEDf0RBQz8EQUL/A8GC/0PBgv9DgYJ/Q0FCf0NBgn9DggL/QAAAP1DQkP9/f39/fr6+v329vf9/////ZaWlv0AAAD9DQgL/QoG'
'~$b64_ico += 'CP0KBgn9CwYJ/QsGCf0LBgn9CwYK/AsGCvwLBgr8CwYK/AwGC/wMBgz9DAYN/QwGDfwMBg38DQcP/A8JFPwMAgv9DgAE/RhDXv0VpuX9A7P//QCh+P0Cifr9AXj6/QF5+v0Advv9AXT7/QFz+/0BcPv9AWz7/QFp+/0BZvr9AWj8/QFY9/0BRPD9AUTs/QFA6P0BP+P6AUDq/wEx09cAFZ8YAAAAAAAAfwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAAAMAAAAALgMckCEC'
'~$b64_ico += 'Ev9cAjn50wCM/dgAj/3lAZX9/AKs/a8EeP0oBBr9BwQD/RkEEP0ZBRD9FQUN/RQFDf0VBQ39FQUN/QwFB/0WBA79SgMw/W4BRv1oAUT9UwI4/UYCL/1BAiv9OgIn/TMCIf0tAh79KAMc/SQEGP0gAxX9HAMT/RoDEf0YBA/9FQQP/RUFDf0UBQ39EQUM/RAFC/wPBQv8DwYK/RAHC/0QCQ39EAoM/Q8JC/0OCQv9AAAA/UNDQv38/P39+fn5/vb39/3////9lpaW/QAAAP0NCAv8DAgK/A0KDP0MCAr8CwYJ/AoGCPwLBgj8CwYJ/AsGCfwLBgr8DAYK/QwGC/wMBgz8DAYM/AwGDP0NBg39DQYO/A4IEvwQCRX9DgAE/RUYJv0YgbT9B7f//QCj'
'~$b64_ico += '+v0Bi/j9AXv6/QB6+v0Befv9AXf7/QF1+/0Bcfv9AWz6/QFq+/0BaPr9AGb7/QFY+P0BRvH9AUTs/QFB6f0CQOT5AUHq/wEz0sUAEZkPAH//AgAA/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAACsCG28kAhX/PAIj+cQBhP3dAZH97AGa/fADov1xBU/9DQQF/RQEC/0cBBL9FgUO/RYEDv0WBQ79FwUP/RMFC/0NBQj9NgMi/XECR/12AEz9XwE+/VEBNv1JAjD9PwIq/TkC'
'~$b64_ico += 'JP00AyH9LQMd/ScDGv0jBBf9HwMV/RwDEv0ZBBH9FwQP/RUEDv0UBA39EwUM/REFDP0RBwz9EgkO/RIKD/0OBgr9CAAE/QIAAP0AAAD9AAAA/QwHCv0AAAD9Q0JC/f38/P36+vv99/b2/v////2Wlpb9AAAA/Q8KDPwAAAD8AAAA/QQAAvwLBgn8DgoM/AwICvwKBgj8CgYJ/AsFCf0LBgn9DAYK/QwGCvwMBgv8DAYL/QwGDP0OBg78DwcO/A8GD/0QChX9EAMO/RIACf0YVnr9DLD7/QCn//0Ci/f9AX37/QF9+/0Bevv9AXj7/QF1+v0Bcfr9AG/7/QFr+/0AZ/r9AWn7/QFW9/0AR/H9AUbt/QFC6f0BQeb5AULx/wEw0KkAAAAAAFX/AwAA'
'~$b64_ico += 'AAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAwAAAAAnABdBJgIX+SgCF/uqAnD82gCP/fEAn/3aBJj9QwQs/QoDAv0dBBL8GwQR/BgED/wYBQ78GAQO/RkED/0PBQn9GgQQ/VsCOv2BAVH9bQFF/V0BPP1UATj9SAEw/UACKf05AiX9MgIg/SwDHf0oAxr9IwMX/R4EFP0bBBL9GAQQ/RYED/0VBQ79EgQM/REFC/0TBw39EwkP/Q0ECf0DAAD9AAAA/QkFB/0iHyH9SUhJ/XVyc/2EhIP9Eg8Q/QAA'
'~$b64_ico += 'AP1FRET9/f38/fr7+/339/f+/////ZWVlf0AAAD9BgUF/UVDRP1iYmL9KCco/QcFBv0AAAD9AQAA/QsGCP0OCgz9DAgK/QsGCf0MBgr9DAYK/AwGCvwMBgr8DQcL/A4GDPwOBg38DwYN/A8GEP0QBxP9EQgV/RMABf0VLkr9DZ/h/QGs//0Bivf9AYH7/QGB+v0Bevv9AXb8/QF0+/0Bcvv9AW/6/QBs+v0Aavv9AWr7/QJU9/0BR/H9AUfv/QFE6/0AQej4AT7u/wIszn8AAAAAAD+/BAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAEAAAAAJQAcGysDG+EbAw//fAJS++EBlf30AaL9wgOF/ScEGf0SAwn9IAMU/RsDEPwaBBD8GQQP/RkEEPwZBA/9DQQI/TMEIP17AU39fQFP/WgBQf1eAT39UwE2/UgBL/0/ASr9OQIk/TICIP0sAh39JgMZ/SEDFf0eAxP9GgQS/RcEEP0WBQ79FAUN/RIGDP0TCA79EgcM/QYAAv0AAAD9Eg0Q/UhGSP2PjIz9xsbF/e3q6P37+PX9/////fb19P0dGBr9AAAA/UVFRf39/f/9+fr6/vf39/7////9lJWU/QAAAP0AAAD9j4+P/f////3s6ef9xsbF/YeGhv08Ozv9BwUG/QAAAP0HAwT9DgoM/QwIC/0LBgn9DAcK/AwG'
'~$b64_ico += 'CvwNBwr8DQYL/A0GDP0PBw39EAcP/RAGEP0RBhH9EwkY/RIACP0VGCj9EYvJ/QGt//0Ah/f9AYL6/QCB+v0Be/v9AXf7/QF2+/0Bc/r9AHH7/QBu+/0Bbfv9AWr7/QFS9v0BS/T9AUvy/ABH7vsBROv5AT7o/wAow1IAAAAAAFWqAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVQAAAzMAAAUpAhi4JAMW/0cCK/rLAYb99gGj/bIFev0cBA/9GAMO/SAEFP0bAxH9GwMQ/BoDEPwbAxD9GAQO/RIFC/1OAzL9igFX/XYB'
'~$b64_ico += 'Sv1nAUD9XQE9/VEBNv1GAS79PwIp/TkCJf0xAiD9KgIb/SYDGf0gAxX9HAMS/RkEEf0XBA/9FQQO/RMFDf0VCA79EgcN/QQAAP0DAAH9NTM0/YuKiv3Y19X9/fr5/f////3//Pr9+vb0/fTv7f338u/94d7b/SAaHP0AAAD9RENE/f39/P76+vr+9/b3/v////2UlZT9AAAA/QAAAP2FgoL9///9/fXw7f3//fv9/////fn39v3FxcX9b29v/R0aHP0AAAD9BQEC/Q8KDP0MCAr8DAcK/QwGCv0MBgr8DQYM/Q0HDf0OBg39EAcP/REHEfwSBhL8FAkY/RQBD/0WCBX9EXet/QOt//0Ah/f9AoT6/QGC+/0BfPr9AXj7/QB3+/0Adfv9AXL7/QFw'
'~$b64_ico += '+/0Ab/r9AWj6/QFU+P0BUff9AUzz/QFI7PsBR+/9ATzh6QAjqiQAAAAAAAB/AgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMAAAAAKgIZeSoCGf8lAhT5qQFv/fkBqP2hAmr9FAMK/R0DEf0gAxP9HAMR/RwDEfwbAxD8HAMR/BYDDf0bBA/9awND/Y8BWv1yAUn9ZgJA/VwBPP1QATX9RwEu/T8CKf04AiT9MAIg/SoCG/0lAhf9IAMV/R0DE/0ZBBD9FgQO/RQEDf0UBg79FQcP/QYAAf0FAAP9R0ZH/a+vr/339fT9/////f/6'
'~$b64_ico += '+P318vD98+/s/fTv7f308e798u/t/fn08v3h3Nn9GBYX/QAAAP1ERET9/P39/vn5+v729vf+/////pSUlP0AAAD9AAAA/YSAgP38/Pz98e7s/fXx7/3z7+399/Lw/f/9+/3////96Obk/YyNjP0jIiL9AAAA/QgDBv0PCw79DAcK/QwFCfwNBgr8DQYL/Q4GDP0PBw79EAcQ/RIHEfwTBhL9FAgX/BUFFP0WAA/9E2eZ/QSs//0Ah/j9AYP5/QCC+v0BfPv9AHr7/QB5+/0Advv9AXT7/QFy+/0Bcvv9AWf7/QFV+f0BU/X9AU7y/QFJ7voBSfb/ATjTwioAVQYAVf8DAAD/AQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAACgAGTMrAxv0HQIQ+2ECPPz7Aqv9owNt/RMDCf0dAxH9IAMT/R0DEf0cAxH9HAMR/R4DEvwUBAz9IwMW/X0DTf2MAVb9cQFH/WYBQf1bATv9TwI0/UQBLf0+Aij9NwIi/S8CHv0pAhr9JAMX/R8DFP0bAxL9GQQS/RYED/0TBAz9FQgP/Q0CCP0BAAD9PTw9/bW0tf39+/v9/////fj08v308O399fLv/fTy7/318e/9+vf1/f///P3////9/////erp6P0YFhb9AAAA/URDQ/38/Pz++fn6/vb39/7////+lJWU/QAAAP0AAAD9jo2N/f////38+fj9+fXz/fTx'
'~$b64_ico += '7/318vD99fHv/fTw7f379/T9/////ezr6f2DhIP9FhYW/QAAAP0OCQv9DQgL/AsGCfwNBgr9DQcM/Q4GDf0PBg79EQcP/RIGEf0UBhP8FQcW/RUGF/0YAAv9FWCM/QSr//0Ah/j9AYT6/QCD+/0BgPv9AX77/QB7+/0AePv9AXb7/QF0+/0Cc/v9AmT6/QFY+f0BVPb9AU/z/QBJ7/oBSfX/AS++ggAAAAAAVf8DAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAIfAB8IJgMYySgDGf8nAhb7zwKO/bEEdv0TAwn9HwMT/R8DE/0dAhH9HAIR/RsD'
'~$b64_ico += 'EP0eAxP9FAMM/S0DHP2EAVL9hwFU/W4BRP1lAT/9WQE6/U4BM/1FAi39PQIn/TYCIv0vAh79KAIa/SQDF/0gAxX9HAQS/RgEEf0WBA/9FQUO/RUHD/0BAAD9GxkZ/ZiXmP37+ff9/////fby8P308O799fHw/fTx7/349fT9/////f////3w7+/9xMTE/ZSTk/1oaGj9Q0JD/RALDf0AAAD9Q0JC/fz8/P36+vr+9/f3/v////6UlZT9AAAA/QgFB/w6ODn9lZSU/cjHx/329fX9/////f///f329PL99fLv/ffz8P3z7+79+vb0/f////3c3dz9XFxc/QAAAP0GAQP8DwoM/QwGCv0NBgv9DgcM/Q8HDf0RBw/9EgYQ/RMGE/0UBhP9FQYW/RcI'
'~$b64_ico += 'Gv0aAAz9FVqH/QOn//0Ahfj9AYX6/QGE+v0Bgvr9AYD7/QB7+v0Aefv9AXf7/QF1+/0Ccvr9AWD6/QFX+f0AVPf9AFH0/AFQ9fsBQOL5ABePNwAAAQAAf/8CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVAAADAAAAACgCF3csAxz/FQMM+YICVP3HA4n9GwMO/R0DEf0gAxP9HgMS/R0CEv0cAhH9HgMS/RMDC/0zAyD9iAFV/YEBT/1uAUX9ZQFA/VkBOf1MAjH9QgIr/T4CJ/03AiP9MAIf/SkDGv0kAxj9IAMV/RwDEv0ZBBD9FgQO/RYIEP0RBQv9AgAA/VJQ'
'~$b64_ico += 'Uf3e3d39/////ff08f318e/99/Py/fTw7/38+ff9/////fTz8/2zs7P9ZWVm/SYkJf0IBQf9AAAA/QAAAP0BAAD9DAcK/QAAAP1EQ0P9///9/fr6+v329vb+/////pWVlf0AAAD8DwsN/AEAAPwAAAD9CgcI/TEwMP15eHj9y8vL/f////3////99/Tz/fby8f328/L98+/t/f359/3////9rKys/R8fH/0AAAD9EAoN/Q0GCv0NBgr9DgcM/Q8GDf0RBw79EgYR/RMGEv0UBhT8FgYW/BgIHP0ZAAv9EV2L/QKm//0Bhfj9AYb6/QGD+/0Bgvv9AYH7/QB++v0Bevv9AXj7/QF2+/0Cb/r9AV75/QBb+f0BWfj9AVLz+wFR/P8AMMPLAAAACgB/'
'~$b64_ico += '/wIAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAErAB0jKgIa7iQDFvwuAhz8sQJ2/TADHP0aAg79IQMU/R4DEv0eAxL9HAMR/R8DFP0UBAv9NgMh/YoBVv17AU79bAFD/WIBPv1XATj9TAEx/UMCK/08ASb9NgIi/S8DH/0pAhr9JAIX/SADFf0dAxL9GQQQ/RUEDv0XBxD9CgAG/QwICf2TkpL9/////f359/3z8O39+PXz/fXy8P37+Pb9/////efn5v2Kior9Ly4u/QQAAv0AAAD9BgEE/Q0HC/0QCg79EAoO/Q4IDP0OCAz9AQAA/UNCQv39/f3++fn6/vf3'
'~$b64_ico += '9/3////+lZWV/QAAAP0OCwz9DgkL/BALDf0LBgj9AwAA/QAAAP0JBwj9TEtM/bKysf3//fz9/////fb08v339PL99vPy/fXx7/3////94ODg/UlISf0AAAD9DgkL/A0HC/0NBgv9DwYM/Q8GDf0RBw/9EgYR/RQGE/wWBRT8FwcX/RkIHP0aAA79D2WZ/QCh//0Ag/f9AYf7/QGE+/0Bgvv9AYP7/QGA+/0AfPz9AHj7/QF4+/0BbPr9AWD6/QFc+f0BV/f9AVb3+QFL9f8CIZh6AAAAAABV/wMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AAACAAAAACsBG6YtAx3/GAMO+m4D'
'~$b64_ico += 'Sf1NAzL9FAML/SIDFf0eAxL9HgMS/RwDEv0fAxP9FAMN/TMDH/2JAVT9egFN/WsBQv1gAT39VAE2/UkBLv1BASr9PAIn/TYCIv0vAh79KQMa/SQCF/0gAhT9HAMS/RkEEP0WBQ79FwgQ/QQAAP0jISL9xMLC/f////328vH99/Tz/fb08/329PL9/////fDv7/2Ghob9HRsc/AAAAP0GAAT9DwgN/BAKD/0OCA38DAcL/QwGC/0MBgv9CwYL/Q4JDf0BAAD9Q0ND/fz8/P76+vv+9/f3/f////2VlZX9AAAA/Q8LDv0MBwr9CwcJ/QwGCv0NCAr9DwoN/QwGCP0AAAD9AgAA/UJCQ/25ubn9/////f/8+/318vH9+PX0/fTw7v38+vf9///8/XZ3'
'~$b64_ico += 'dv0AAAD8DAcJ/A4IDP0NBgr9DwcN/BAHDv0SBhD9EwYS/RUGE/0XBhX9FwcZ/RgHGv0ZARD9DnOv/QGd//0Ahff9AYf7/QGF+/0BhPv9AYT7/QGB+/0AfPv9AHn7/QF3+/0Bafr9AWL6/QFe+v0BWPb8AVb9/AE5zu0ABz8gAP//AQAAfwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwAAAAAzAxtAMQIg/iMCFvsuAxz9TQMz/RgDDv0hAxX9HQMS/R0DEv0cAxL9HgMT/RYDDf0rAxv9gwJS/XkBTP1oAUH9XwE9/VMBN/1JAS/9QgIp/TsBJP01AiH9LwIe/SkCGv0lAhf9IQMV/RwD'
'~$b64_ico += 'Ef0YBBD9FQMO/RgIEf0CAAD9NzM0/eDf3/3////98/Hv/fj29f318/L9/fv6/f////2rq6r9Kyor/QAAAP0JAwf8EgsR/BAJDv0OBw38DgcN/Q0HDPwNBwz9DAYM/QwHDf0MBwz9DwkO/QEAAf1CQkP9/f39/fr6+v729vf+/////ZaWlv0AAAD9EAsO/QwHC/0MBwv9DAYK/QwHCv0MBgr8DAYK/A8JDP0OCAv9AAAA/QMAAf1bWlv93t7e/f////329PL99/X0/fb08v349fL9/////ZWVlf0FBAX8CgUI/Q4IDP0NBgv8EAcN/REGD/0SBhD9EwYS/RQGE/0XBhX9GAcZ/RkFGP0aCRz9CofL/QCV//0Bhvj9AYj7/QGG+/0BhPv9AYP7/QCB'
'~$b64_ico += '+/0Bffv9AXv7/QJ1+/0Bafv9AGX7/QFe+v0BWPf6AVP7/wEjkqAAAAAAAH//AgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AAACAAAAATgBJLg3AST/IwMV+ioDGv0iAxT9HgQT/R0DEv0dBBL8HAMS/R0DEv0ZBBD9IwQW/XkCTf12AUr9ZgFB/V0BPP1SATb9SAEw/UEBKf07AiT9NAIg/S8CHf0qAxr9JAIY/R8CFP0dAxL9GQQQ/RUEDv0XCBH9AQAA/UdERf7t7e39//37/fXz8f359/b99vLx/f////3l5OT9WFdY/QEAAP0HAQX9EQsQ/BAIDvwOCA38DggO/Q8HD/0PCA/9DggP/Q4I'
'~$b64_ico += 'D/0NCA/9DQcP/Q0HDv0PCRH9AgAE/UJBQv39/f39+vr6/vb29v7////9lZWV/QAAAP0QCxD9DQcM/Q0HDP0NBwz9DQcM/Q0HC/wNBwv8DQcL/QwGC/0OCQz9DwgL/QAAAP0ZGBn9n5+f/f////37+ff99/Tz/fj19P318vD9/////ampqf0JBwj9CgUI/Q8JDP0NBgv9DwYN/REGDv0RBhD9EwYS/RUGFPwWBhX9Fwca/RkCE/0VGS/9BZXm/QCP//0AiPj9AIj7/QGF+/wBg/v8AIT6/QGC+v0Bfvv9Anv7/QFy+/0Aavv9AWX6/QFc9/0BXv/7AkDS+gQQPT4AAAEAAABVAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAVQBVAwAAAAA8AyZIQgIp/jIBH/siBBX9HwMT/R4DE/0eBBP9HAMR/RsEEfwcBBL9GwUR/RsEEP1rAkT9dwFM/WMBPv1bATz9UAE0/UcBLv1AASn9OgEk/TQCIP0uAhz9KQMa/SUDGP0gAxX9GwMS/RkEEP0WBA79FwgQ/QEAAP1QTU3+9PPz/v37+v328/P9+ff2/ff19P3////9vby8/SQiI/0AAAD9EgoQ/BEJD/wOBw38DwcO/A8ID/0OCBH9DwgR/A4IEv0OCBH9DgkS/Q4JEvwOCBD8DQkR/RAKEv0CAAb9RENG/fr6+/34+Pj+9vb2/v39/f6Uk5T9AAAA/RALEf0NCA79DQgO/Q0IDv0NCA39DggO/Q4IDf0OBw39DQcM/QwG'
'~$b64_ico += 'C/0OBwr9EQsO/QgDBv0AAAD9YmJi/fHx8f3////99vTz/fn39f318fD9/////a+vr/0JCAj9CgUJ/Q8HDP0OBgz9EAcO/REGEP0TBhH8FAYS/BQGFPwWBhX8GAoc/RkADP0RMVH9AZ/7/QCK+f0Bifr9AYj7/ACG+/wAhvv9AYT7/QCC+/0Bfvv9AXr7/QFx+/0Aa/v9AWT5/QFg+foBWv//AiKBuQAAAAAAf/8CAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AH8CAAAAA0sCLb5MATD/KQIa+h0EEv0fAxT9HQQS/RsEEP0aBBH9GgQQ/RsEEf0TBQz9VgI2/XUBSf1fAT39WAE6/U4BM/1EAS39PwEo/ToB'
'~$b64_ico += 'Jf00AiH9LQId/SgCGf0kAxj9IQMV/RwDEv0ZBBH9FQQO/RgJEf0CAAD9REFC/fb19f38+fj99/X0/fn49/349vb9/////ZKRkf0HBAX9CQEG/RMLEfwOBw78DwcP/A8HD/wPBw/8DwgR/Q8JE/0PCRP8DwkT/A8JFP0OCRP9DgkU/Q4JFP0PCRT9EQsV/QIAB/1HRkj9/////f////7////+/////Zuam/0AAAD9EAwT/Q0ID/0NCA/9DQgP/Q0IEP0NCA/9DggP/Q4IDv0OBw79DQcM/Q4HC/0NBwv9DQcL/REKDf0AAAD9NzY3/eDf3/3////99vTy/fr49/318vH9/////aenp/0EAgP9DQgL/Q4HDP0PBg38EAcO/RIGEPwTBhH8FAYS/BUG'
'~$b64_ico += 'FP0WBhT9Fwgc/RkACP0MV4X9AJ///QGI+P0Bi/v9AYn7/QCH/P0BhPv9AIP7/QGA+v0Bf/v8AXj7/QFv+/0Bavv9AWT4/QFi//wCOsL8BAQYPwABAQAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQBVAwAAAABPADFDVAE1/koAL/shAxP9HAQR/RwEEv0bBBD9GgUQ/RkFEP0bBBD9EgQK/T0CJf1xAUf9XAE6/VYBN/1MATH9QgEr/T4BJ/05ASP9MgIg/S4CHf0oAhr9JAIW/SADFP0dAxP9GQMQ/RYEDv0XBxD9BgAC/TIuMP3t7Oz9//v6/ff19P359/b9+fn4/f////10dHT9AAAA/RAIDf0SChD8DwcN/A8H'
'~$b64_ico += 'D/wPCBD9DwgR/BAJE/wPCRX8DwkV/A8JF/wPCRf9DwkX/Q4JFv0OCRf9DgkX/Q4JFfwQCxj9BgIN/TY1OP3IyMj9xsbG/cLCw/3MzM39c3J0/QEBBP0QDBb9DggR/Q4IEvwOCBH9DggS/Q4IEv0OCBH9DggQ/Q4HD/0PBw78DgcO/A4HDfwNBwv9DQcL/REKDvwAAAD9IiIh/dXU1f3////99/Xz/fr49v318vH9/////ZGQkP0AAAD9DwkN/Q0HC/wPBwz9EAYP/RIGEP0TBhH9FQYT/RYGFfwXBxf9GAcZ/RcFEv0GfcL9AJb//QGJ+f0Bivv9AIj6/QCE+/0Agvv9AYH6/AGA+vwBfvz8AXj8/AFx+/0BbPv9AWb9+gBW+v8CGWGxAAAAAAB/'
'~$b64_ico += '/wIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AH8CAAAAAF4BPKVdAT3/PQEn+RkDD/0cBBH9GQQQ/RgED/0YBQ/9GQUP/RMEDP0lAxb9ZgBB/VoBO/1SATT9SQEu/UEBKv08ASb9NwIi/TECH/0sAhz9JwIa/SQDF/0gAxX9HQQT/RoEEf0XBA79FgcP/Q0DB/0aFxj92djY/f////349vX9+vj4/fn4+P3////9aWlp/QAAAP0SCg/9EAgP/RAIDvwPCBD8DwcR/A8IEv0PCBX8EAkX/A8JF/wPChn8Dwkb/Q8KG/0PChv8Dwob/A4KG/0OChr9DgoZ/Q4JF/0PChj9DQgV/QkHDP0KBxD9CwgR/QsID/0KBw/9DgkW/Q4J'
'~$b64_ico += 'FfwNCRX8DQkW/A4JFfwOCRX9DgkU/Q8JFPwPCBP9DwkR/A8IEPwPCA/8DwcP/A4HDfwOBwv8DAYK/BAKDv0CAAD9Gxoa/dDPz/3////99vTz/fr49/329fP9/////m1tbP0AAAD9EQoO/Q4GC/0PBg39EQcP/RIHEf0UBxH9FQYU/BYHFvwXCBn9GAES/RMgOP0Cm/L9AI77/QCL+v0Aifv9AIf7/QCE+/0Bg/v8AYH7/AGA+/wBffv8AXb7/QFx+/0BZ/j9AWP//AIxp/gEAAQ1AAEBAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfwB/AgAAAABZADclYQE+9GABP/4xAh/9FQQM/RoEEP0YBA/9FwQP/RcEDv0WBQ39FQQM/VQB'
'~$b64_ico += 'N/1aAD39TgEz/UYBLv0/ASn9OwEl/TUBIf0xAh/9LAIc/ScCGP0iAxf9IAQV/R4EEv0bBBH9FwQP/RQFDf0SBg39BgQF/bi2tv3////99vTz/fr5+P35+Pj9/////WZlZf0AAAD9FAsR/RAHDv0PBxD8DwgQ/A8IEfwPCRP8DwgV/A8JGPwPChr8Dwsb/A8LHv0PDB/9Dwwg/A4MIfwPDCH8Dgwg/Q4LIP0OCx38Dgsb/A8KGvwPChn9DgoX/A8KGPwQCxn9DwoY/A8KGfwPChj8DgoY/A8KGfwPChr8DgoZ/A4KGfwOChj8DwoX/A8KFv0PCRX8EAkU/A8JEvwQCBD8DwcO/A8HDP0OBwv9DAYK/REJDf0FAAL9GhkZ/dXU1f3////99vX1/fn3'
'~$b64_ico += '9v36+Pf9+Pn4/T08Pf0CAAD9EAkO/Q4GDPwQBw38EQYO/BIGEPwTBhH8FQcU/BYGFf0XCRz9GQAI/QtTgf0An//9AIj3/QCM+/0Bivv9AYj7/AGF+/wBgvv8AYH7/AGB+v0Bevv9AXP7/QFt+vwAbP/4AVDp/wEJOJ0AAAAAAACqAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABVAFUDAAAAAGcAQH5pAEH/YgA/+ioDGf0VBQz9FwQP/RcFD/0WBQ79FgQO/Q8ECP06AyT9XAE9/UoBMv1EAS39PgEo/TkBI/0zAiH9LQId/SoCG/0nAhj9IgMX/R8DE/0cAxL9GgQR/RcEEP0UBQ39FggQ/QAAAP2CfoD9/////ff19P37+vr9+Pf4/f//'
'~$b64_ico += '//14dnf9AAAA/RMLEP0QBw79EAcQ/RAIEfwQCBP8DwgU/A4JFfwPChj8Dwob/A8KHfwPCyD8Dwsi/A8OJfwPDif8DQ0n/Q4NJv0ODSf9Dg0l/Q8NI/wPDCH8Dwsd/A4LHPwPCxv8Dwsa/A8KGvwPCxv8EAsb/A4KG/wOCxz8Dwsd/A8LHvwPDB38Dwsd/A8LHP0PCxv8DwoZ/Q8JFv0QChb8EAkU/BAJEfwQCBD8EAcP/Q8HDf0PBwv9DgcL/REKDv0DAAH9JSMk/ePi4/3//f39+Pf2/ff29v3//f391tXV/RIREv0KBQj8DwgM/A8GDPwQBg38EQYO/BIGD/wUBhH9FQcU/RYHFv0WBhb9FQcU/QSE0P0AlP/9AIv6/AGK+/wBiPr8AYb7/AGG'
'~$b64_ico += '/PwBhvz8AYb7/QGD+/0Bevv9AXT8/AFv+vsBZf/9AR5y6QoAABkAAQMAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABfAD8IcAFG1W4BRP9eATv7HQQS/RYFDv0WBA79FQUO/RYFDv0RBQr9HwMT/VIBNf1KAjD9QgEs/T0BJ/04ASP9MQEf/SwCHf0oAhr9JAMX/SMDF/0fAxT9GwMS/RkDEP0WAw79FAQN/RYID/0FAAL9QD0+/fr6+v36+Pj9+vn5/ff39/3////9l5SV/QAAAP0UCxH9EAgP/RAHD/0QBxH9EAgT/BEJFfwPCRf8DgoY/A8KHPwPCx/8Dwwj/A4MJfwODin9Dg4s/Q4OLv0NDy/9DQ4u/Q0OLf0ODiz9Dw4p/Q4M'
'~$b64_ico += 'JP0ODCL9Dwwg/A8LHv0PCx39Dgsc/Q4LHfwOCx/9Dgsf/Q4LIPwOCyL8Dg0j/A8NI/wPDCP8Dgsh/Q8LH/wPCx38Dwoa/Q8KGP0PCRX9EAkU/RAIEv0QBw/9DwgP/Q8HDf0PBwz9DgYL/RIKDv0BAAD9PTs8/fb29v37+/r9+fj3/fb09P3////9l5aX/QAAAP0PCQ38DgYL/BAHDfwQBg38EQYP/BMGEPwUBhL9FAYT/RUJGf0XAAn9DTVU/QCg//0Ai/r8AYv7/AGI+/wBh/v8AYv8/QGK/P0BiPz9AYb7/QGB+/0BePv9AHH4/QBx//kCO77/BAANbgABAQAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAACqAFUDAAAAAHYATEl1AUr/cgFI+1YB'
'~$b64_ico += 'Nv0TBAv9FgUO/RUFDf0UBQ39FAUN/Q8FCf1AAin9SgEw/T4CKf07Aib9NgIj/TACH/0rAxv9KAIa/SQCF/0hAxX9HgMT/RsDEf0aAxH9FwQP/RUEDf0TBg39EAUL/Q4LDP3Pzs/9/////fn4+P35+fn9/////cPDxP0KCAn9DwgN/REJD/0QBw/9EAcQ/BEIE/wRCRX9EQkW/RAKGf0QCxz8EAsg/Q8MI/0ODij9Dg4s/Q4PMP0NDzT9DRA2/QwQN/0LDzf9DA81/Q0PMv0ODi79Dg0o/Q4NJf0PDST9Dgwi/Q4LIP0OCyD9Dgsg/A4LIfwODCP8Dgwl/A0MJvwODif8Dg0p/A4NKPwODCj9Dgwl/Q8MIv0PDB/9Dwob/Q8KGP0QCRf8EAkU/A8I'
'~$b64_ico += 'Ef0PCBD8EAgP/Q8HDf0OBwz9DQcK/RIKD/0AAAD9bWpr/f////339/b9+vn5/fn49v39/Pz9RURE/QEAAPwQCQ38DgYM/BAHDfwQBw78EQYP/BMGEf0UBhL9FQYU/RUHGP0VAQz9B3i6/QCc//0BjPj9AYz8/AGM+/0AjPz9AYj7/AGH+v0BiPv9AYP8/QF8+/0Bdvr9AXb/+QFY8P8BCznDAAAAAgAA/wEAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAAfwFRlngBTP9zAUj5SQMu/Q8FCf0VBQ79FAUM/RQGDf0QBgn9IwQW/UcBL/0+ASf9OQEk/TMCH/0uAx79KgIb/ScDGP0kAxf9IQMV/R4DFP0bAxH9GAMP/RgED/0VBA39EgQM/RUI'
'~$b64_ico += 'D/wAAAD9enh5/f////349/f9+fn6/fz8/P3t7Oz9Kico/QcCBf0TChH9EAcP/REIEfwRCRT8EgkV/BIKF/wRCxr9EQwd/RAMH/0QDST9Dw4o/Q4PLf0ODzL9DBA4/QwRPf0ME0D9ChNB/QoSP/wLETz9CxE4/Q0PNP0OEDD9Dg4q/Q4NKPwODSb8Dg0k/Q8NJfwPDCX8Dg0m/A4OKvwODyz8Dg4r/A4OLv0OEC78Dg8v/Q4OL/0NDSz9Dw4p/Q8NJf0PDCH9EAoc/RAKGfwQCRb8EAgU/BAIEfwQCBD9EAcO/RAHDf0PBwz9DgcL/REKDv0BAAD9qaio/f////349/f9+Pb2/f////3Pzs79DAoL/AsGCPwOBwz8DwcN/BAHDfwRBg78EgcQ/RIH'
'~$b64_ico += 'Ef0UBxL9FAgW/RUBCv0QLUn9AaD8/QCP+v0BkPv9AY77/QGL+v0AiPr8AYf7/AGJ+/0Bh/v9AYH7/QF5+/0Bdfj8AWz//QMfcfoFAAAvAAECAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAHMARQt+AVHZcQFI/3UBSfw8Ayb9DwUJ/RUFDf0TBQz9EwYM/RMGDP06ASb9PQEn/TYBIf0xAR79LAIb/SgCGf0lAxj8IgMW/R8DFPwdAxP9GwQS/RkEEP0WBA79FAQN/BIEDPwTBg39CwMG/CMgIf3s6+z9/Pz8/fr6+v34+Pr9/////mhlZ/0AAAD9FAsS/Q8HDv0RCRH9EQkT/REJFP0RCRf9EgoZ/BILHf0RDCD9EAwj/Q8NKP0ODy39Dg80/QwR'
'~$b64_ico += 'O/0KEkD9CRNH/QgTSv0HE039CBVM/AgTRv0KEUD9DRE8/Q4RN/0ODzD8DQ4p/A4NKfwODSn8Dg4p/A8OKfwNDiv9Dg8v/Q4PM/0NDzT9DRE2/A0ROf0NETj9DRE3/Q0PNP0ODzD9Dg8s/Q4MJv0PCyH9EAsd/RAJGf0QCRb9EAgS/RAIEf0QCA/9EAcO/A8HDf0OBwv9EAkN/QkEBv0eGxz95eXk/f38/P34+Pj99/b1/f////1wb2/9AAAA/RAKDvwNBgv8DwcM/BAGDfwRBw/8EQYP/BMHEfwTBxL9EwcW/RUCC/0Hdrf9AJz//QCP9/0Bjfv8AYr7/ACK+/wBh/v8AYf7/AGH/PwBhPr9AXr7/QBz9/0Bdv/5ATmt/wQABHgAAQIAAAAABAAA'
'~$b64_ico += 'AAAAAAAAAAAAAFUAVQMAAAAAgQBSQX4AUP5sAEP8dgFK/TIDH/0QBQr9FQUN/RMFDP0QBgr9IgMV/T8BJ/00ASH9LwId/SoCGv0nAhj9IwIW/CADFfwdAxP9GwMR/BoDEP0YBBD9FgUP/RUFDf0SBA38EQUM/BMIDv0AAAD9j4+P/f////339/f99/j4/v////68u7v+BgMF/REJD/0PCA79EAcQ/REJE/0RCRT9EQkV/REKGP0RChz9EQsf/RENJP0QDSj8Dw4s/A4QM/wNETv9ChJC/QgUTf0FElL9AyF0/QMgdP0DE1v9BhVX/QkUTf0KEkT9DBE9/Q0RNvwNDy78Dg4s/A8PK/wPDiz8DQ8s/A0PMv0NEDX9DQ85/QwRPf0LEj/8CxNE/QsT'
'~$b64_ico += 'Q/0LEkD9DBE8/Q0QOf0NDzP9Dg4s/Q8NJf0QCyH9Dwoc/Q8JGP0PCRX8EQkT/BAIEfwQCA/8EAgO/BAHDf0OBwv9EwsP/QAAAP1iX2D9/////fj4+P35+Pj9/f38/ePi4v0YFRf9CAMG/A0HDPwOBwv8DwYN/BAGDfwQBg78EQcQ/BIHEP0SCBX9FAAI/Q4xT/0Bof/9AJD6/QGP+v0Bjvr9AIz7/AGL+v0BiPv8AYj7/AGH+/0Bfvv9AHf5/QB5//oBUdz/AwMgwwAAAAEAAAABAAAAAAAAAAAAAAAAfwA/BAAAAACIAFd9gQBS/24AQ/h1AUr9KgQZ/REGCv0VBQ39EgUL/REGC/0zAh/9NQIg/S0CHf0oAhv9JQMY/SMDFv0fAxP9HAQS/RoD'
'~$b64_ico += 'Ef0YBBD9FwQP/RYFDv0UBA39EwUN/REEDPwRBgz8CgIF/SYiI/3u7u79/P39/fr6+v36+vv++fn5/To3Of0FAQT9EQoS/A8HD/0QCBH8EQgT/REJFvwRChj8EQoa/REKHf0RDCL9EA0m/RAOK/wNDzH8DRE4/AwUQv0JFU39BBhe/QESav0DdeD9AXDf/QATdf0DGWj9Bhda/QgVTv0KEkP9DBE7/A0RNvwODzH8DhAx/Q8QMfwOEDP8DRI3/AwRPfwKEUD9CRJH/QcUTv0HEVD9CBVT/QgUTv0JE0f9DBJB/Q0RO/0OEDP9Dw4r/Q4MJf0PCyD9Dwob/RAJGPwRCRb8EQkT/BEIEfwQCBD8EAgP/Q8HDv0OBw39DwkN/QUEBf3CwsH9/////fj4'
'~$b64_ico += '+P339/f9/////Xl4eP0AAAD8EAoO/A4GC/wOBgv8DwYM/A8GDfwPBg39EQYP/REGEPwSBhP8EgUP/QWCyf0Amv/9AZH4/QGR+/0AkPv9AZD7/QGN+/wBivz8AYr7/QGF+/0BgPv9AXv7/QJm+v4ED0H1AAAAJQAAAQAAAAACAAAAAAAAAAH/AAABAAAAAI8AXrp8AE3/bgFF+nEBSP0jBBX9EgYL/RUGDv0RBgv9GgMR/TQCIf0sAxz9JwIa/SMCGP0hAxX9HgMT/RwDEv0aBBD9GQQQ/RYEDv0UBA39FAUM/RIEDP0RBQz8EAQK/BIIDfwAAAD9hoWF/f////339vf99/f3/f////2ioaL9AQAA/BMKEv0PBxD8EAgS/BAIEvwQCBX9EQkY/RIK'
'~$b64_ico += 'GvwRCx79Egwh/RENJf0QDiv9DxAx/Q0QOf0LEj/8CRRL/QYXW/0CFm39AS2d/QGS+/0BkPv9ATCs/QAYe/0EGWj9BhZY/QkUTP0LEkL8DBE9/A4QOPwNEDj9DRA4/A0ROvwMEj78CxNE/AkTS/wGFVj9BBRh/QMjgfwDGHD9BBZh/QYVWP0KFEz9CxND/Q0RO/0ODzP9Dg4r/Q8MJf0PCx/9EAoa/BAJF/wQCRT8EQkT/BAIEf0PCA/9DwgO/Q4HDf0QChD9AgAB/UZERf38/Pz++fn5/vn4+f3////93t7e/RQREvwJBAf8DQYL/A4GCvwOBwv8DwYM/A8FDPwPBg38EAYP/BAJFPwSAAL8Ckhw/QCn//0Bk/j9AZP7/QGR+/0Bkfv9AY38/AGK'
'~$b64_ico += '/PwBjPz9AYj7/QGF+/0Bffj9AHb/+gMfa/8HAABiAAEDAAAAAAQAAAAAAAD/AQAAAACMAFkUkQFf6HUASf9xAUf8bwFF/R8EEv0SBgz9FQUN/RIGDP0kAxf9LAIc/SYDGP0iAhb9HwMU/R0DEv0ZAxH9GAQQ/RcEDv0VBA79FAQM/RMEDP0SBQz9EQUL/REFCvwQBQr9CwIG/RYRE/3f39/9/////fn5+v38+/z99/j3/TUxNP0GAgb8EgoS/RAIEf0QCRT9EAkV/RAJF/0RChn9EQod/RIMIP0RDSX9EA4p/RAOL/0OETf9DRM//QoUSPwHFlj9BBpr/QEVgP0BVc39AZf//QKZ//0BXdn9ABiR/QEde/0DGGf9CBZX/QkUSv0LEkP9DhM//A4S'
'~$b64_ico += 'Pf0NEj78DBNB/AsTRfwJFE/8BhZc/AIVZ/0CJZH9AZb5/QBKvP0BEXT9Axlr/QYWW/0JFE/9DRNE/Q0QO/0PDzH9Dw0p/Q8LI/wQCx78EAkZ/BAJFvwQCRT9EAgT/Q8IEf0PCBD9DgcP/Q4HDv0QCQ/9AwEC/ba2tv7////++Pf3/fj4+P3////9YF5f/QAAAP0QCg78DAYK/A0HCvwOBgz8DQYM/A4GDPwPBg38EAcQ/BECDPwPFST9A53q/QGb//0BlPn9AZP7/QGR+/0Bj/v9AYv7/QGL+/0BiPz9AYX8/QF9+P0Bf//4AzaZ/wYAAJwAAgQAAAAAAwAAAAD/AH8CAAAAAJgDZkOVAWL+cgFG/HEBR/1sAUP9HQMR/RQFDP0VBQ38FgYO/CgD'
'~$b64_ico += 'Gv0mAxj9IQMW/R4CE/0cAxH9GQQR/RYEDv0VBQ39FAUN/RMEDP0RBAv9EAUL/BAFCvwQBAr8DgUK/BEIDf0BAAD9V1RV/f////35+fn++Pf3/v////6vrq/9AwED/REKE/0PBxH9EAkT/RAJFf0QCRj9EQoa/RELHf0RCyD9EQ0k/RENKP0PDi79DxA1/Q4SPf0MFEb9CRZS/QQZZP0DHXz8AiGf/QGB8f0Bl/z9AZX8/QGG9P0AJa79AB6M/QIbdf0GF2L9CBZU/QsVS/0MFEf9DRRE/Q0URP0LFEj9ChVQ/QcWXfwDGm38ABN6/QBMxP0Bpf/9AYPy/QAen/0AHIH9Axlt/QcXXP0KFU39DBJB/Q0QOf0PDi/8Dw0n/BAMIvwQCx38EAoZ/Q8J'
'~$b64_ico += 'GP0PCRX8EAkU/A8IE/wPBxH8DggQ/REKEv0BAAL9TUpM/f////36+vr99/f4/f////26u7r9BAID/Q0HCvwMBgn8DAYK/A0GCvwNBgv8DgYL/A4GDPwPBg39DggR/RAAA/0GcKf9AKb//QCU9/0BlPv9AZL7/QGR/P0Bjfv9AYz7/QGL+/0AiPv9AYH5/QGA//sCSbv/BAAK0gBmmQUAAAAAAAAAAb8AfwQAAAAAnAJmbZgBYv9tAEP5cQFH/WoAQv0dAxH9FQUO/RUGDv0bBRL9JQMY/SEEFf0eAxP9GwQR/RkDEP0WBQ/9FQUN/RMEDP0RBQv9EQQL/RAECv0PBQr8DwUK/Q4FCv0NBQr8EAgM/QEAAP2lpKT9/////vf3+P75+fn+/////k9N'
'~$b64_ico += 'UP0CAAT9EgwV/Q4IFP0PCBX9EAoY/RAKG/0RCx39EAsg/RAMJP0QDSj9EA4s/Q8PM/0OEjv9DBNC/QoVT/0GGF39Ahtx/QEai/0BPMH9AZn//QGV+v0Blvr9AZ7//QBGzv0AG5n9AB+F/QMab/0HGGD9CRdW/QwVT/0MFUz9CxVM/QsWUP0IF1r9Bhlp/QMfgPwBG5j9AHXm/QCb/P0Bnf/9AEvQ/QAYl/0BHYD9BRpq/QcWWf0KFEr9DBI//Q0QNv0PDiz9EA0m/A8LIfwQCh39EAoc/RAKGfwQCRf8DgkV/A8IFPwPCRL9DQgQ/QwGDv0LCAv9zs7O/f////34+Pj9/Pz8/fX29f0sKir9AwAC/A0HCvwLBgn8DAYJ/Q0GCv0NBgv8DgYL/A0G'
'~$b64_ico += 'DP0NCA/9DgAA/Qo8W/0Aqv/9AJj4/QGY+/0AlPv9AZH7/QGO+v0Bjfv9AY37/QGJ+/0BhPr9AID//QFY2f4FAhj1Bg0aJwAAAAAAAAABfwB/BAAAAAChAGmWlQBe/20BQ/lwAUf9awBC/SEEFP0WBQ79FwUO/R0EE/0gAxX9HgQT/RoEEf0YBBD9FQQO/RQFDf0TBQz9EAQL/Q8FCv0PBQn9DwQK/A8FCfwNBQn9DQUJ/Q4FCf0IAgT9GRQW/eXl5f3////++Pj4/v////3Z2dn9EQ4U/QwGEv0OCRb9DgkX/Q8JGf0QChz9EAsf/RAMIf0QDCX9EA0p/Q8OLP0PDzP9DhE6/Q0SQP0LFEn9CRZY/QUZaf0BHoH9ARud/QFl4f0Aov/9AZn7/QGa'
'~$b64_ico += '+v0Bov/9AXPr/QAerf0AIpL8Ahx8/QQYaf0HGF79CxdX/QsXVP0LFlT9CRha/QcZZP0DHHb9Ah+P/QIvuf0Blvv9AJr7/QGe/P0BhfT9ASKz/QAgk/0CG3r9Bhdj/QkVU/0MFEb9DRE8/Q8PNP0ODSv8Dw0n/A8MI/0QDCD9EAse/A8LHPwOCRn8DwkY/Q4JFf0NCBP9EAsV/QAAAP13dnj9/////fj4+P349/f9/////XRzc/0AAAD9DgkM/QsFCPwLBgn9DAYJ/QwGCv0NBgr9DQYL/A0GDfwOAgf9DBQg/QOe7P0AoP/9AZv7/QGW+/0Akvv9AY/7/QGM+v0BjPz9AYr7/QGF+v0AgP39AWfy+wcJLP8GAwlUAAAAAAAAAAT/AAABAAAAAKUA'
'~$b64_ico += 'a7mOAFj/agBB+m0ARP1uAEL8JQMV/RYFDv0ZBRD9HQQT/RwEE/0aBBL9FwQP/RYEDv0TBAz9EgUM/RAFC/0PBQr9DgQK/Q4FCf0OBQn9DQUJ/A0FCf0NBQn9DwgK/QEAAP1JSEn9/////fr6+v729vb+/////ZSSlf0AAAL9EQwa/Q0JGP0OCRr9Dwod/Q8LH/0QDCL9EA0n/Q8NKvwQDir8Dw8y/Q4ROv0NEj/9DBRH/QoWUf0GF2D9Axx1/QEgkf0CKrf9Ao/3/QGh/f0Bn/v9AaD7/QGi+/0BnPz9ATbK/QAhofwBHon8Aht0/QUYZ/0IGGD9CRhc/QkYXf0IGWT9BRtx/QEghv0BG5z9AU/U/QGn//0Bnfv9AZ36/QKm//0BTtf9AByk/QEh'
'~$b64_ico += 'kP0EG3P9Bxhe/QoWT/0ME0L9DA87/Q0PMfwODSr8Dw0o/A8NJvwODCP8Dwsg/Q8LH/0PChv9DQkY/QwIFv0OCRb9BQIL/SooLf309PT9/Pz9/vf3+P7////9trW1/QMCAv0MBwn9CgYI/AsGCf0LBgn9DAYJ/QwGCf0MBgr9DAYL/QwHDf0LAgT9BIG3/QCr//0Bmvj9AZf7/QCU+/0Bkvv9AY77/QGL+/0Bifz9AYb7/QGA+/0Acv35BxE+/wgABnoAAQEAAAAABAAAAABIAEgHpgBt2YoAVP9mAD78awFC/W4BQvwpAhn9FwUO/RsFEf0bBBH9GgQR/RgEEP0VBA79EwQM/RIFDP0QBQv9DwUK/Q8FCf0OBQn9DQQJ/Q0FCP0NBQj8DAUI/AwF'
'~$b64_ico += 'CPwQCQz8AAAA/YKAgf3////99/f4/vr6+v7////9T09S/QEACv0RDh39DQoc/A4KHvwPDCP9Dwwl/Q8NKP0PDiz8DxAv/A4QM/wPEjr9DhNA/Q0TRf0LFk/9CBdb/QQabP0BIIf9AR2h/QJK0/0BqP/9AaP7/QGn+/0BqPv9Aaf7/QKz//0BZOf9ACC0/AAjlvwBHoH8BBt2/AcabfwIGmf9Bxlo/AUab/wCHX79ASOX/QAcrv0Cdun9Aa7//QGj+/0Bo/v9Aqr8/QGK9P0AI7z9ACOf/QIdhf0EGmz9CBda/QoUTP0MEkP9DRA6/A0PMvwNDi78Dg4s/A4NKf0PDCf9Dwwk/Q0LIf0NCh39DQkb/Q0JF/wOChb9BQML/b+/wP3////99/b3/v//'
'~$b64_ico += '//3o6Oj9GRcY/QUBA/0LBwn9CgYI/QsFCP0LBgj9CwYJ/QsGCf0LBQr8CwgO/QsAAP0GWH79AbP//QGb9/0Bmfv9AZX7/QGR+/0BkPv9AYz7/QGK+/0Bh/v9AIP6/QB5//kGF0v/BwAKpAABAgAAAAADAAAAAIQAURmlAG3viABV/2cBPvxqAUH9awFC/S8CHf0VBA79GwQR/RoFEv0YBBD9FQQO/RMEDf0RBAz9DwUK/Q4FCf0NBQn8DQUJ/AwFCP0MBQj9DAUI/AwFCPwLBQj8CwYI/A0HCvwEAgL9srOz/f////329/f+/////u3s7f0gHir9BwQW/Q8MH/0NCyH8Dgwk/A4NJ/wODiv9Dg8w/Q8RM/wOETn9DRE+/QwTQf0NFUf9DBdQ/QkY'
'~$b64_ico += 'Wv0GGWv8Ax18/QEjmP0BHbL9AXrr/QK1//0FrPv9B7D7/Qmx+/0Lsfv9C7r//QaY9v0AJsj8ACan/AEikfwEH4D8Bh15/Agdc/wGG3H8BBx6/AEei/0BI6T9ASzE/QKe+P0BsPv9A637/QKt+/0Dq/v9A7H//QFQ3v0AH7H9ASOY/QIce/0GGGf9CRZZ/QsVTf0ME0P8DBI+/A0ROfwNEDT8Dg8z/Q0OLv0ODSr9DQwn/Q4MJP0ODCH9DAoc/BANHf0AAAj9g4KJ/f////329vf++vr6/v////1DQ0P9AAAA/Q0IC/0JBQf9CQUH/AoFCPwKBQj8CwYJ/AsFCPwKBwv8CwAA/Ac2TP0Bsf/9AJ75/QGb+/0Blfv9AZL7/QGR+/0Bjvv9AYv7/QGJ'
'~$b64_ico += '+/0BhPn9AXz/+wYeWf8HAAfBAP//AQAAAAAAAAAAlQBeLqoAcPqHAFT+ZgA9/GcBQP1sAUP9NQIh/RQEDP0aBBH9GAUR/RYFDv0TBQ39EgQM/RAFC/0OBQn9DQUI/QwECPwMBQj8DAUI/QsFCP0MBQj9CwUH/AsFB/wMBgj8CAMG/BIND/3f3t/9/////vv7/P7////+xsbH/QkHFv0ODSH9DQwj/Q4NKP0ODiz9Dg8t/A4QNP0OEzr9DhM9/Q0SQv0ME0f9CxVM/QkXU/0JGFz9Bxtq/QMcevwBIY79ASOn/QAxyf0Iqfv9Drn8/RO3+/0Xt/v9G7r8/R+7/P0gu/v9IL/9/QZL3fwAIrr8ASei/AIgivwFHn/8BR58/AUefP0DH4f9ASKY/QAf'
'~$b64_ico += 'r/0GTdj9FLv//RO2+/0St/v9ELf7/Q60+v0Kuvz9BJX3/QAlyP0BJqr9ASGQ/QQbd/0GGGX9CBZZ/QoVUf0KFEn8DBJE/AwSQP0MEDz9DA83/Q0PM/0ODy79DQ4r/QwNJv0MCyL8Dw0h/AIBEf1JSFD9/////f////36+vv+/////XV0dP0AAAD9DQgL/QkFB/wJBQb8CgUH/AoFB/wKBQj8CgUI/AoHCvwKAQL8CBgh/QKp8f0Ao//9AZ36/QGY+/0Ck/v9AZD7/QGN+/0BjPz9AYn7/QGF+f0Agv/8BiNe/wkACdoASJEHAAAAAAAAAACbA2NAsABz/ogAVfxiADz9ZwE//WsAQv0/ASf9FAQN/RkEEP0VBA/9FAUN/RIFDPwQBQv9DgUJ/Q0F'
'~$b64_ico += 'CPwMBAj8CwUI/AsFB/wLBQj9CgQH/QoFB/0KBQf9CgUH/AwGCfwDAAH9IiEh/eDg4P3q6ur+4+Tl/fDw8P2Skpb9AQEQ/RAQKf0NDSn9DQ8t/Q0QMv0NETj9DBI8/QwTQf0LFEj9CxZP/QgWVf0IF1v9Bxli/QUabP0EHXz9AiKO/QEnov0BIrf9B1nf/RnC//0hu/v9Jr77/S7C/P0xwvz9M8D7/TW/+f07zP39Hofx/QAlyP0BKrH8ACOZ/AIgivwEH4f9AyCL/QEjlf0CJ6b9ACC8/Rp76/0xy//9K737/Sq//P0nvfv9I737/R66+v0Wv/39BFLh/QAfuf0BJKP9AR6M/QIbef0FGWr9Bxdg/QgWWP0KFlP9CxRM/QoSRf0LEkD9DBE8/QwP'
'~$b64_ico += 'Nf0MDzH9DA4s/QwNKfwNDSX8BwUZ/R8dKP3f39/96err/eTk5f3y8vH9kZCQ/QAAAP0LCAn9CAQG/QkEBvwJBQb8CQUH/QkFB/wJBQf8CQUH/AkEB/wJBgn9BZfQ/QCr//0BnPn9AZr7/QKU+/0BkPv9AY37/QGL/P0Aifv9AIX4/QCE//wGJF//CgAJ7QsWQhcAAAAAAAAAAJ4DZE+2AXf/jQBY+18AO/1kAT/9ZwFC/UwCL/0VBA39FwQP/BQEDfwSBQz8EAUL/A4FCvwMBQn8DQYJ/A4IC/wOCAv8DggL/A0JCv0NCAr8DQgK/A0ICv0MCAr8DAgL/A0IC/0QDA/9Ghoa/R8dIf0iHir9Hx0n/RcVKP0QDyb9EBEr/RASMv0PEzf9DRQ9/QwV'
'~$b64_ico += 'Q/0KFkb9CRZN/QgYV/0HGmD9BRxq/QUdcf0CHXn9AiCG/QIklP0CKKX9Ai63/QAny/0ek/T9Msn9/TW/+v1AzPz9MaX7/Tu2+/1Hzfr9SMj6/U7R/P1Ewf39BDra/QAovP0BJqj8ASSa/AIhlf0CIpb9ASSh/QEotP0BK8v9NKv2/UDO/P08xfv9PMb8/T3I+/04xPv9NMD6/S7H+/0dm/b9ACbN/QIotf0BJaT9AiOT/QIfg/0DHHb9BRtt/QYZZf0HGFz9CRdW/QkWTv0KFEf9DBNB/Q0SO/0OEjb9DxEy/A8QLP0ODiT9Dw4g/RsaI/0gHSP9Hxwg/R4eHv0YFhf9DAgK/QwICv0LCAr9CwgJ/AwJCfwMCAr9DAgJ/QwJCvwJBgj8CAUI/QkA'
'~$b64_ico += 'Af0Ega/9ALP//QGd+P0Bm/v9AZT7/QGQ/P0BjPv9AYr7/QCJ+/0AhPn9AYX//AglXP8MAAz6BREuLAAAAAAAAAAAogBoWLwBef+SAFz7XAA7/WEBP/1hAUD9VAE1/RgDD/0WBA/8FAUN/BEFC/wPBQr8DQUJ/A0FCfwFAAL9AAAA/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/QAAAf0AAAf9AAAQ/QAAGf0AAB79AQIo/QEDLv0CBzT9BQk+/QcOS/0HD1P9BQ9d/QMSbf0CFHz9AReK/QAXk/0AF5z9ABir/QAcuf0AG8j9BTjg/UDF/P1Gy/v9Ssj7/VTX+v0XY/r9MI75/V7d+/1e0vz9YtT7/Wvh'
'~$b64_ico += '/f0ia+v9ACHJ/QIqt/0BJqn9ASWi/QEkov0BJ679ACW//Q9G3f1T0Pz9UND6/U3N+v1P0vv9Oqb7/UvI+/1Hzfv9Qsf6/UDP/f0PVen9ABfJ/QAduP0AGqn9ABic/QEVj/0BEoH9AhBz/QMQZ/0FD1v9Bw5V/QcMTf0GCT/9Agc1/QADL/0AACf9AAAi/QAAGf0AABD9AAAG/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/QAAAP0AAAD9AAAA/AMAAfwICAr9BwAA/QZpk/0Bt//9AZ/4/QKb+/0Clfv9AZD8/QGM+/0Bifv9AYb7/QGD+v0Bhf/9CSRR/Q4AD/4ICCU9AAAAAAAAAACiAGZhvgB7/5wBYvpcADr9XgE9/VwB'
'~$b64_ico += 'PP1ZADr9IAMU/RMFDP0TBQz9EAUK/Q8FCfwOBgr9BgIE/SYjJP1kY2T9YmFh/WNiY/1jY2P9Y2Nj/WNjY/1jY2P9Y2Nj/WNjY/1jY2P9ZGNj/WRkZP1kZGX9ZGRp/WVkbv1iYm79Y2N0/V5hdf1UXnv9SFuD/TVUiP0jUJH9Dk2c/QNLpP0CTar9Ak20/QFTv/0BV8f9A1rM/Qpe1P0SYdj9Gmbg/R5i6f01kvP9V9j8/VvR+/1m2fv9Xsn7/QE59v0dY/f9dOH8/XTc/f153Pr9huf6/Vmw9/0AKtv9AS7E/QEotf0BJ639ASiw/QIruP0AIcj9LXbr/XHl//1n1vv9Zdb6/WTc+/0VWvn9Q576/WXi+/1X0Pv9Vtj8/T6z+/0haO39HGbf/RNg'
'~$b64_ico += '2P0HXdP9AVfL/QJTxP0CUbz9Akyx/QNKq/0DSaX9CEid/R1Olv03Vo79RFiD/U9aeP1cYHf9Y2N2/WBfbf1kY2v9ZGNm/WNjY/1kZGT9ZGNj/WNjY/1jY2P9YmJj/WNiY/1jYmP9YmJi/WFhYf1jY2T9IyIi/QMDBfwIAAD9BlV3/QG6//0Bn/j9Apv8/QGV/P0BkPz9AYz7/QGI+/0Bhfv9AYL7/QCB/P0MHkj7EgAS/w0GIE4AAAAAAAAAAKQAaWO9AHj/pABo+l0BOv1cATv9WAE5/VsBO/0rAxv9DwUK/RMFDP0QBQr9DQQJ/BAIDP0AAAD9YmFh/f////3////9/////f////3////9/////f////3////9/////f////3////9/////f//'
'~$b64_ico += '//3////9/////f////3////98////djy//234//9g87//U6///0Wrf/9AKf//QKp//0Brf/9ALP//QG7//0Jxf/9Hsv//TbS//1G2P/9Vt///WDe/f1l1/v9btn7/Ybp+/1Snfj9AC7x/QZB9P13zPv9lur7/ZXl+/2c5vr9nOf8/RhS6v0AK9L9ASzA/QEquf0BK7v9AjDD/QAm0/1erPX9juz9/YHf+/2F5Pz9a876/QA59P0cVfb9geT7/XHe+/1r2vz9Yt38/Vrg//1I1//9N87//RvH//0Dv//9Abj//QKy//0Cqf/9AqT//QCk//0HqP/9O7j//X3N//2v4P/90u///e79//3////9/////f////3////9/////f////3////9/////f//'
'~$b64_ico += '//3////9/////f////3////9/////f////1hYGD9AAAA/AwAAP0FSGT9Abf//QGe+P0Bm/z9AZT8/QKO+/0Bi/v9AYf7/QGE+v0Ag/39An72/REUOPsVABf/DgUfWQAAAAAAAAAAqABoZLwBeP+uAG76YQE+/VkBOf1XATf9WAA5/TcCI/0OBQn9EgUL/Q4FCf0MBAn8DwgM/AAAAP1cXFz9/f39/fTz8v339vX99/b2/ff39/339/f99/f3/fj3+P339/j99/f4/fj4+P349/j9+Pj4/ff4+P359/j99/j4/e/0+P3i7fj9yuL5/azT+f18wvj9SLH5/RWj+f0Anvr9AaD6/QGl+v0Brfr9BLb6/RW9+v0xxfv9Q8z6/VLS+v1i1/z9ctz7/X7h'
'~$b64_ico += '/P2H4fr9m+v7/Stk8/0ANO39AC7v/VqY+P219/v9sOn7/bXq+/3I+/z9W5T0/QAm3P0EMs39AS3D/QErw/0ALs79DUHj/Zfa+/2l7fz9nub8/aXx/P1osPj9ADDu/QAx8f1vrfn9nPH8/YTh+/163/v9atn6/VfT+v1Ey/r9McL7/RO6+f0Ds/n9A6r6/QKi+v0Cnfr9AZv7/Qag+f0vqPn9Zbn6/Z/P+v3E4Pn92un5/evy+f309/j99/f4/ff4+P73+Pf++Pf5/ff4+P339/j99/f3/fj49/349/f99/b2/ff29v308fH9/f39/V1dXf0AAAD9CgAA/QY/WP0DtP/9AZ75/QGa+/0Ckvv9Ao38/QGK+/0Bh/v9AYX6/QCE//0Ec+X9FQko+RgB'
'~$b64_ico += 'HP8SAh1eAAAAAAAAAACqAmxjvAB7/7kAdvpsAUP9VAE2/VQBNv1TATX9QgEq/RIEC/0PBQr9DgUJ/Q0ECPwOCAv8AAAA/VxbW/3////99/b2/fn5+f35+fr9+fn6/fn5+f35+Pr9+fj6/fn5+f34+Pn9+fn5/fn5+v35+fr9+fr5/fn5+f34+fr98/f5/ebw+v3N5vr9sNf6/YHG+v1JtPr9FKf6/QCh+/0Bpfz9Aq38/QO2/P0Pvvv9KsX7/ULO/P1a1v39bdz8/Xzh+/2Q5vv9nen8/azw+/2U0fr9BTrt/QE35v0AL+f9KFrw/cPy+/3J8vv9zPH7/dj6+/2r1fn9Azno/QEz1/0BL8z9Ay/M/QAn1v0+b/D9yPr9/bjt+/236/v9v/j7/UqH'
'~$b64_ico += '9/0ALuz9ADLo/Sta8f268fz9o+r7/Zfm+/2I4/v9ct37/VrV+/1Fzfv9LsT8/Q68/P0Bsfv9Aqf6/QGg+v0Cn/z9CqX8/S+t+/1gufn9ns/6/cfj+/3e7fr97vX6/ff4+v36+fr9+vr6/vj5+f75+fr9+fn5/vn5+v75+fr9+fn6/fr6+v35+vr9+fn5/ff29f3////9XVxc/QAAAP0JAAD9BjhQ/QOy//0Anfn9AZf7/QKR/P0BjPv9AYn8/QGI/P0Bg/n9AIT//QVkyf0YARn5GgMh/xUCGmEAAAAAAAAAAKoCb2C+AX3/wQB9+nsBTf1NATH9UQE1/U0BMv1MATD9GgQQ/Q4FCf0OBQn9DAQI/A8ICvwAAAD9YF9f/f////39/fz9/////f//'
'~$b64_ico += '//3////9/////v////3////9/////f////3////9/////f////3////9/////f////35///97Pf//dLr//2w2v/9hMr//Uy6//0Tq/z9AKb8/QKs/f0Btf/9B7/9/SXI/f1A0fv9Wtv7/XXi/P2N6Pz9n+r7/a/t+/237fv90//8/W+a9/0AKeX9Azbe/QE14f0CM+r9sM75/ej9/P3j9fv94/X7/ev8/P09bvP9ACve/QQz1P0ENdX9ACXc/X6h9f3o//390PH7/c7y+/3H8vv9Jlz0/QAw5f0EOeD9ACjh/ZWx9v3b///9t/D8/ajv/P2S6fz9eOL9/V3b/f1Cz/z9JcT9/QO6/f0Arvz9Aaf9/QKl//0Iqv/9MLP//WfB//2d0//9xuX//eX1'
'~$b64_ico += '//31/P/9/////f////3////+/////v////7////9/////v////7////9/////f////3////9/////f////1cXVz9AAAA/QsAAP0FNEz9BK3//QGa+v0BlPv9AY/7/QGK/P0Bh/z9AYb7/QGA9/0AhP/9Ckum/R0AEvoaBCT/FAIZYwAAAAAAAAAAqgBtVLwBe//FAYD7lAFf/UkALv1PATP9SwEw/U0BMv0mBBj9CwYH/Q4FCvwMBQn8DwgK/AEAAP1TUlL96Ojo/eDg4P3j4+P94+Pj/eLi4v3j4uP94+Pj/eLi4v3i4+L94uLj/eLj4/3i4uP94uLj/eLi4/3h4eP94eHk/d/g5f3Y3uf9xtfq/aXI7P17uO79T6zz/Rui9f0Cnvf9AqP3/Qau'
'~$b64_ico += '+P0fuvr9Rcb6/V7P+v141vr9kd77/abi+/3C8fz9zPP7/dT0+/3m+fz9Mlvv/QAo3P0DM9f9BDXY/QAp5f1xj/X9///8/e73+/3x9/v9///8/Zax+P0AKub9BDXb/QE03P0EOOf9xNb5/fL//P3m9fv97v/7/bzV+f0EOen9ATTc/QMy0/0BK9P9KUrf/dLg+v3M6Pr9vOT6/ajh+f2V2/r9edT5/VrK+P08vvf9HrT3/Qaq9/0CoPb9Apvy/Qqc8P01pe/9bLTt/ZO/6f2zzeb90Nvl/d7h5v3h4eT94uLk/ePj5P3i4+P94+Pj/eLi4v3i4uL94+Pj/eLi4v3i4uL94uLi/eLi4v3g4OD95+fn/VNTU/0AAAD9CwAA/QU0Tf0DqP/9AJX6/QGR'
'~$b64_ico += '+/0AjPz9Aoj8/QKG/P0Bg/v9AHr4/QCB//0SMXb9IQAR+hwFJP8XAhxhAAAAAAAAAACnAHBGvAF6/8ABffyuAXP9UwA0/UwAMP1KATD9SgEx/TMCIf0MBQf9DwUJ/Q0FCfwMBQj9CgUH/QwHCf0VEhP9FRIT/RQRE/0VEhP9FBES/RUSE/0VEhP9FBIT/BUSE/wVEhX9FhMX/RoXHf0aGCH9Ghgl/RkaLP0YGTX9Fho9/RccRf0YIlL9FSRe/Q8jaP0KJXr9BiyU/QEto/0BLar9BDC3/Qo1w/0NOMv9Ej3W/RQ/3P0YQ+P9ETrr/YGe+P35//v98vv7/cDO+P0CMeL9ATDR/QAuzP0DMc/9AC7c/SZT7f3z9vz9+/z7/fn6+/3///v94+v8/RJF'
'~$b64_ico += '7/0AMuP9AC7h/S5b8f30+vz99vr6/fL4+/3///z9kKn1/QAm3/0EM9H9AS3I/QAtxf0AKcj9CzPN/Rc6z/0XO8/9FTjI/RQ0vf0SMrf9DzCx/Qsvq/0JLKH9BSqY/QUniv0FIXb9CSBr/Q0fYf0SHlb9Fh5N/RgdRf0YGjz9GBk5/RcXL/0bGiz9Gxkm/RgWHv0YFxz9FxUX/RMRE/0UERP9ExES/RMQEv0TERH9ExER/RMQEP0TERH9DAgK/QcGB/0HAAD8BTdV/QKl//0Akfn9AY77/QGJ+/0Bhvz9AoP8/QF9+v0Aefz8AXf6/BsYRPwiABj5HwMi/xsDG1UAAAAAAAAAAKsEbze8AXv8vAF6/sEBgfxnAED9RwAt/UkCL/1HAS79PgEn/RIE'
'~$b64_ico += 'C/0NBQj8DQUJ/AwFCfwMBQj8CgQG/QcBA/0IAQP9BgED/QcCA/0HAwT9BwME/QcCBP0HAwX8BwMF/AkEB/0HAgf9AAAA/QAAAP0AAAb9AAAM/QEBG/0LDi79Cg80/QoSP/0KFUf9CRZQ/QcZXP0FHGz9BB56/QIhjP0AIpj9ACOi/QAmrv0AJ7f9ACnA/QAsyv0AK9f9Ez/m/eHn+v3////9bYjt/QAi0P0EMMT9ACvA/QAtw/0CMdD9AS/l/bnI+v3///z99/n7/fn5+/3///z9XIP2/QAu7P0AK+f9bIz0/f///f34+Pv9+fn8/f///f5Sd/D9ACXW/QQuxf0AKr39ACm3/QIptf0AJrL9ACKu/QAjrf0AIqr9AB+f/QAdlv0AHY79AhyE/QMb'
'~$b64_ico += 'ev0FGW79CRhl/QoYXv0LFVP8CxNG/QsSQP0MEDz9DBA2/QsNLv0KCyX9Cwoh/QAADP0AAAT9AAAA/QAAAP0AAAD9BgIF/QUBBP0GAgP9BQED/QUBA/0GAQL9BQEC/QUBAv0HAwT9BwYJ/AgAAPwEPWH9AaH//QCN+f0Bi/v9AYX7/QCB+/0AfPv9AXf5/QB3//0HX9j9IwMk/SECH/sgAx//GAMbSgAAAAAAAAAAnQBhIrkBd/W/AX7/ygGJ/IkCWP1AASj9SAEu/UMBK/1CASv8HgMT/AsFB/wNBQn8DQUJ/AwFCPwMBQf8DAYI/QoFBv0LBgf8CwYI/AsGCP0LBwj9CwcI/AsHCfwMBwn8CAQG/BsZGvxjY2T9Y2Nl/WFgZf1paG/9ODhG/QgI'
'~$b64_ico += 'Iv0QEzP9DhM5/Q4VQP0MF0j9CxlQ/QkZWP0HHWX9Bh9z/QUhgf0EJIn9AySR/QInnf0CKaj9Aiu0/QMvvv0AJMv9S2fg/Zip7f0PNtD9ACe9/QIqtv0BKbT9ACq6/QUvxP0AJNj9ZYTz/f///f35+fv9+Pj7/v//+/61yfv9ADj0/QA08f2uvvj+///8/vf4+/7//fz+7fL8/RxL6v0AK879Aiq7/QEmrP0BJaP9AiSf/QMkm/0DI5f9BCKS/QQijv0EIIf9BR59/Qcedf0IHG39CRpj/QoZXv0LGVj9DBdQ/QwVR/wNFEH9DRI8/Q8RNf0OEDD9Dg8q/Q0MI/0RECP9WFde/WRjZ/1kYmb9Z2dn/URERf0FAwT9CgYI/QoGB/0JBgf9CQUH/QkF'
'~$b64_ico += 'B/0JBQb9CAUG/QgFBf0IBgn9CAAA/ARFc/0AnP/9AIn4/QGH+/0Bgfv9AHr7/QB5+/0Bdvj8AHf//RU9oP0oABX9IAQi/B4DHf0aBBU6AAAAAAAAAAB/AFUMuQF44cYBg//IAYb8tAF1/UcALP1CASv9QQEq/EIBK/wsAhz8DAUH/A4FCfwNBQj8DAUI/AwFCPwJBAX8HgMT/Q4DCfwJBQb8CgUH/QoFB/0KBgf8CgYI/AwHCfwEAAL8JCEj/Pv7+/3////9/////f////2ioqb9AAAT/RESL/0MEC/9DRE3/Q0UP/0MFUP9CxZK/QsYVP0KG179CR1n/Qgfbv0HIHf9BSF+/QQjiv0CJpf9ASek/QEprv0AIbP9AB22/QAmr/0BJqb9ASWh/QEm'
'~$b64_ico += 'pP0BKK39Aiu6/QAqzP0YQuP96+77/f39/P75+vv+/fz7/vX5/f0gWPT9D0r3/uvw/P7///v+9/j7/v///P65yPj9AS7d/QIuxf0CKK/9ASOd/QIgkP0EH4n9BSCG/QYfgf0GHnn9Bx1z/Qccbf0JG2j9Chpj/QwZXvwMGVb8DBZN/QwVR/0OFEP8DxI8/A4SOP0OEDL9Dg8t/Q4NKP0PDiX9CAYa/SAeKv339/b9/////f////3////9np6d/QAAAP0MCAr9CQUG/QkFBv0JBQb9CAUG/QgEBf0IBAX9CAQF/QgGCf0HAAD8BE+L/QCV//0Ag/f9AYL7/QF7+/0BePz9AHj8/AF1+vwBcf39JRtk/SUAF/wgAyD9HgMb9hoAGiYAAAAAAAAAAAAA'
'~$b64_ico += 'AAG+AXrDzQGH/8YBhPvSAYv9bQFD/TsBJf1CASr9PwEo/ToBJP0SBAv9DQUI/Q0FCfwMBQj8DgUJ/AIFAfxFAi79HAMS/QUFA/wKBQf8CgUH/AoGB/wKBgf8CgYI/AoGCPwKBgn8x8fI/f39/f329vb9/f3//cDAw/0ICBz9DQ4m/Q0OKv0NEDD9DRE2/Q0UPf0NFUH9DBVG/QwWTf0MGVX9Cxtd/QkcY/0IHGj9Bx5w/QUfev0EIoP9AyKN/QUlkv0GJpP9AiSR/QMijP0DIoz9AiOT/QEmn/0BKLD9Ay3B/QAj1/2ktPX9///9/vj5+/74+Pv+///8/muS+P07Z/f9///9/vr6+/729/v+/////XqX8P0AIc79BC24/QEmo/0BIZD9BR6B/Qcd'
'~$b64_ico += 'dv0IHXH9CRxu/Qkbaf0JGmT9CRld/QsYV/0MF1P9DhhO/A4WSPwOFEP9DhI//Q4SO/0PETb9Dg8x/Q4OK/0ODif9Dg0j/Q8OIf0CARH9Pz5F/fn5+f74+Pj+9PT1/f39/f1ramr9AAAA/Q0JCv0JBQf9CQUG/QkFBv0IBQb9CAQF/QgEBv0IBAb9CAYI/QcAAP0DX6n9AI3//QB9+P0Be/v9AXf7/QF1/P0Bdfr8AHj//Axa2P0uAjf9IAId+yACHv8cAxvnDwAPEQAAAAD/AKoDAAAAALsBeKXTAYv/ygGG+dgBj/2uAW/9PAEk/UABKP09ASb9PQEm/R4DEv0NBgj9DgUJ/AwFCPwPBQr8AAUA/WECPv00AyP9AQQA/AsFB/wKBQb8CgYH/AoG'
'~$b64_ico += 'B/0KBgj8DQkL/AAAAPyioqL9/////vb29/7////+6+vr/RwcKv0ICB39Dg4m/QwOKf0NEC39DhEz/Q4SOv0MEjz9DRNB/Q0WR/0MF039CxlT/QoZWf0JGl39CRtj/Qcdav0HHnL8Bx5z/AYdc/0HH3X9Bx92/QYgev0EIYT9AiOQ/QElof0EKrT9ASLL/U9v6/3///3++fn7/vj5+/7///z+v9D8/pKs+v3///z+9/j8/vv7+v7////9PWLl/QAjwf0DKKv9ASKV/QUfhf0HHXT9CRpq/QoaY/0LGF79Cxha/QsXVf0MFVD9DRVL/QwVRv0OFUL9DxNA/Q4SPf0PETn9DhAz/Q8PLv0ODir9DQ0m/A4MIv0NDB79EQ8e/QAACf1sa2/9/////vj4'
'~$b64_ico += '+P77+vv9//39/URDQ/0AAAD9DAgJ/AkFB/wJBQb9CQQG/QkEBv0JBQb9CQQG/QgEBf0IBAb9BgMF/QNrxv0Ag//9AHj5/QF1+/0Ac/v9AHH7/QFu+f0AdP/9IDCY/TAAKv0dBBv7IAId/xwCGNgAAAAGAAAAAL8AfwQAAAAAswF0gdQBjP/QAYr50wGK/dgBj/1gATv9NwEh/TwBJf05ASP9LQIc/Q8ECfwOBAn8DQUI/BAFC/wABQD9dAJK/WMBQP0ABAD8DQUJ/AoFBvwKBgf8CwYH/QkGB/0OCgv8AAAA/HBvcP3////+9vb3/vr6+v7////+R0dO/QIBEf0PDiP9DAwk/Q0OKPwODir8DhAu/A0RNf0NEjr9DRM9/Q0UQf0NFkf9DBZK/QsX'
'~$b64_ico += 'T/0LGFT9ChlX/QoaXfwKGmD8CRlg/AoaX/0KHGT9CR5q/Qgfdf0FIID8ASGQ/QEkpf0AKsH9Djrc/d7k+/3///z++fn7/vz8/P75+vz+8vb8/vz8+/74+vv+///8/t7l+/0NOdn9ACm5/QIknfwDIIn9CBx2/QoaaP0KGV/9DBhY/Q0WUv0NFk79DRVK/Q0TRP0OE0H8DhM+/Q4SO/0OETn9DhEz/A8QLv0PDy39Dg4o/Q4NI/wODCH8DQsd/Q0KGf0PDRv9AQAH/aWkpv3////+9vb2/v////7p6en9GhgY/QQBAv0KBgj9CQQG/QgEBv0JBQb9CQQG/QkFBv0JBQb9CAUG/QgDAv0GChT9AnLm/QB5//0BdPr9AXL7/QBx+/0BbPr9AG39/QVj'
'~$b64_ico += '6v05C1/9KgEt/RsCFvoeAhv/GwIWwQAAAAIAAAAAfwA/BAAAAACxAnJZ0QKJ/9MBi/rTAYv93wGU/a0Bb/01AB79OgEj/TgBIv01ASH9FgMN/Q0FCP0OBQn9EQUL/QAFAP1zA0n9mQNj/QAEAPwNBQn8CgUH/AoFB/wKBQf9CQYH/QwHCf0BAAD9ODY3/fv6+/38/Pz99vf3/v////6Lio79AAAG/RAPIP0MDCD9Dgwi/A0NJv0ODyn9DhAu/Q0PMf0NEDX9DhI5/Q0SPP0MEj/9DRRC/Q0WRf0NF0j9DRZL/Q0YTv0MF1D9DBdQ/Q0ZVv0LGl39Chxn/QcddvwEH4T8ACOb/QMrtf0AIM39jaDv/f///f73+Pv++vr7/vv6+/79/Pv++/v7/vj4'
'~$b64_ico += '+/7///3+pbXz/QAhyf0DKbD9AiOW/AYeff0JG2r9Cxhc/Q0XVP0OFk79DhRI/A4URPwPE0H9DhI+/Q4SOvwOETX8DhEy/A4QLvwPDyv8Dg4p/A8NJ/0ODCP8Dgwf/A4LHP0NCRn9DQoY/QkGEv0RDxX93t3d/f////729vb+/////ry8u/0DAgL9CgYH/QkFBv0JBAb9CQQG/QkFBv0JBQb9CQQG/QkFBv0JBgn9CQAA/QUaNv0Bd/r9AHL7/QFx+/0Bb/v9AG37/QFo+P0Acv/9Hjqm/UIASv0iAyX9HAEW+B4CGv8aARahAAAAAAAAAAN/AH8CAAAAAJkAZijHAYH31gCM/tgBjfzZAY794wCW/WoBQf0vARv9OQEi/TMBH/0jAhX9DgUI/Q8F'
'~$b64_ico += 'Cv0RBQv9AAUA/VsEPP3OA4z9BQIC/QgEBvwKBAf8CgUH/AoFB/0KBgf8CgYH/AkEBv0MCgv91NPU/f////339/f+/////tPT0/0MChT9CwgX/Q0LHP0NCx78DQwh/Q4OJP0ODij8DQ4q/A4QLv0OEDD9DhAz/Q4QNv0OEjn9DhM8/Q4UPv0NFED9DhVB/Q4VQ/0NFUX9DhZL/QwYUv0LGVz9CRxs/AUee/wCIY78BCio/AAhwP08XeH9/f3//vv7+/76+vr++/v7/vr6+/77+/v++Pj6/v////1jfuX9ABy9/QQnpP0DIIz9Bxxz/QoYYP0MF1L9DhVK/Q4TQ/0PE0D9DhI+/Q8SO/0PETf9DxA0/Q4PLvwODyv8Dw8p/A8NJvwODST9Dgwh/Q4L'
'~$b64_ico += 'H/0NCxz9DQoY/A0JFvwPCxf8AQAG/EVERv3////9+/r7/vf29v7////+gYCA/QAAAP0NCQr9CQUG/QkFBv0KBQf9CgUH/QkFBv0KBQb9CgQG/AkGCvwJAAD9BS9j/QB6//0Abvj8AXD8/ABs+/0AaPn9AGn9/QVi7v04DGL9OQJL/B8CG/wcAhf4HgIZ/xoCFH4AAAAAAAAABAEAAAAAAAAAVQAqBsQBf9LcAY7/2gGO+9wBkf3lAZb9zAKF/TwBIv0zAR79MAEf/S0CHP0TBAz9DgUJ/REFC/0CBQL9PwMn/fkAoP0vAh79AQQB/QwECPwJBQf8CQUH/QoFB/wJBQf8DgkK/QAAAP2Ojo79/////vb29/76+vr+/////URESP0CAQn9Dw0a/AwK'
'~$b64_ico += 'GvwNDBz9DQwf/A0NIvwODib8Dw4o/A8OKf0PDyz9Dg8t/Q8QMP0PETT9DhE2/Q8SOP0QEjn9DxM7/Q8TPf0OFED9DhZI/QwYU/0LGmP8CBxy/AQfg/wCJJv8ASq2/QUy1f3N1/j9///8/vj4+/76+/v++/v7/vr7+/79/fv99vj8/ShM1/0AIbT9AiOY/QQdfP0JGWb9DBdX/Q4VSv0OEkL9DhE9/RASO/0QETf9EA8z/RAPMP0QDyz9Dw4q/RAOKP0PDSb8Dwwh/A4LHv0OCxz9Dgka/Q0KF/0NChX8DQkT/BAMFfwAAAD9lZSW/f////739/f++/z8/vz8/P06OTn9AQAA/QwICf0KBgf9CgUH/QoFB/0LBQf9CwUH/QoFB/0KBAb8CQYK/AgA'
'~$b64_ico += 'AP0DRJr9AHb//QBt+PwAbPv8AGj8/QFl+f0Aa//9HjCg/UMATv0wBUH8GwIT/B0DF/kcAxf/FwIUVwAAAAAAAAADAAAAAP8AqgMAAAAAuwF6nOEBkv/eAZD54gGT/eEBkv3xAJ/9mQFg/SQCFP0yAiD9LAEc/R4DEv0PBAn9EQUL/QkFBf0iBBT9/wCf/XoBS/0ABAD9DQUJ/AkFBvwJBQf8CgUG/AoFB/wNCQn9AgAA/T89Pv38/Pz++vr7/vf3+P7////9oaGh/QAAAv0ODBj8DAkV/A0KGP0NCxr9DQsc/A4NIfwPDSL9Dg0j/Q8OJf0PDSf9EA8p/RAQK/0PDy39EBAu/RAQMP0QETL9EBI2/Q8SO/0OFEH9DhdL/QwZWf0JGmn8Bh56/AMi'
'~$b64_ico += 'kP0FK6v9ACHH/HWM6f7////+9/j7/vr7+/77+vv++fn7/v///P7L0/b9AyzI/QEnqf0DIIz9Bxtz/AsYXf0NFk79DxNE/Q8SPf0QETj9EBA0/REPMP0RDy39EA4q/RANJ/0PDSX9EA0j/RAMIPwPCx39Dgsb/Q0KGf0NCRb9DQkU/Q0JE/wNCRH8CQUN/RUTF/3i4uL9/////vj49/7////+0dHQ/QsICf0JBAb9CwYI/QsFCP0LBQf9CgUH/QsFB/0LBQj9CwUI/QoFB/0KBAb9BwMI/QJa0f0Ab//9AGz5/ABo/PwBZPn9AGf//QlW4P07B1T9QQNZ/SkCLf0ZAhL8HQMX/RkDFPgXABErAAAAAAAAAAIAAAAAvwB/BAAAAACvAHBk3gGP/+EB'
'~$b64_ico += 'kvrlAZT95gCU/eYBlf3wAZz9YgI9/SMCFf0tAhz9JQIX/RQEC/0QBQr9EAUJ/Q8ECP3dApD91gKK/QcEBP0JBAb8CgQH/AoFB/wKBQb8CgUH/QoGB/0KBQf9BwUG/cjIyP3////9+Pf4/v38/f7y8vL9KSgr/QQDCv0NCxX9DQkV/Q0JFv0NCxj8Dgsa/A4MHf0ODB78Dwwg/Q8NIf0PDSP9EA0j/RAOJfwQDif9EQ8p/REPLP0QEC/9EBE1/Q4SPP0OFUP9DRdR/AoZYfwHHHD8BCCF/QMlm/wAJLf8I0jV/vL0+/79/fv++vv7/vv7+/73+Pr+/////pCi6f0AHLj9BSeb/AQfgPwIGWj9DBZU/Q4URv0PEj79EBA5/RAQMv0RDy79EQ8r/REO'
'~$b64_ico += 'KP0QDST9EA0j/Q8MIP0PCx39Dwsb/Q8LGv0OChj8DQoW/A0IFP0NCRL9DQgQ/A8MEvwAAAD9Y2Jj/f////34+Pj+9/b3/v////2BgIH9AAAA/Q8KDP0LBQf9DAYI/QwGCP0NBQj9DAYI/QwGCP0MBQj9CgYJ/QoCAf0GFDH9AWf4/QBn/P0AaPv8AGb8/AFi+P0AZv/9KiCC/UMAS/0+BVb9IAIc/RoDFPocAxf/GAMS2AAAAAgAAAAAAAAAAQAAAAB/AH8CAAAAAJwAYifOAYX15AGU/uYAlv3pAJX96QGV/fABm/3gAZL9OAEh/SQBFf0pAhr9HQMR/REECv0TBAz9AgQB/aYBbP3/AbH9QgMs/QAEAPwMBAj8CgUH/AoFB/wKBgf9CgUH/Q4J'
'~$b64_ico += 'C/0AAAD9aWho/f////35+Pn99/f3/v////2WlZX9AAAA/Q4LFP0MCRH9DAkT/A0JFfwNChb8DgsY/Q4LGfwPCxv8Dwwc/Q8MHfwQDB78EAwf/BEMIfwRDST9EQ4n/REOKv0QETD9DxI3/Q4TPv0NFUj8CxdX/AkbZP0GHXj9AiGM/AIop/wAIcH9sLzv/v////73+Pr++/v7/vn5+v7////9UW7Z/QAcrP0GJI/8Bh10/QkYYP0MFU79DhNB/Q8SO/0QDzL8EA4r/BEOKfwRDSb8EQwj/REMIP0RDB/9EAsc/Q8KGf0PCxj9DwoX/A4KFfwOCRP8DQgR/Q0IEP0NCA/8CwcM/AkHCf3Ly8r9/////vj4+P79/Pz+9fX1/SwqK/0FAQL9DQgK/QwF'
'~$b64_ico += 'CP0NBgn9DQYJ/Q0GCP0NBQn9DQUI/QsFCP0LBgz9DAAA/QYwdP0Ba//9AGL4/QBi+/0CYfn9AGj//RZBv/1CAEf9QwZa/TkEQv0YAhH9GwIV+BsDFf8YARKnAAAAAAAAAAIAAAAAAAAAAAAAAAD/AP8BAAAAAcUBfsPrAZr/6QGX+uwBmf3uAZn96wCX/fwAov2/AXr9IwIU/SQCFv0hAhb9FQMN/RMEDf0ABAD9cAJH/f8Bs/2lAm39AQQA/A0FCPwKBgf8CwYH/AsGB/wKBgf9CgcH/QgEBv0UEhP9397f/f39/f74+Pj+/Pv8/vX19f0wLzH9AwIF/Q0LEvwLCBD8DAkR/A0KE/wOCRT8DgoV/A8LFvwPCxj8EAsZ/BALGvwQCxv8EQsc/BEN'
'~$b64_ico += 'H/0SDSL9EA0l/BEPKv0RETL9DxI6/Q4TQv0MFU39Chha/QcbbP0FH4D8BSea/AAcs/1bdd79/////vj4+v76+fv+//37/uru+v0XP8T9ACKi/QUghf0IGmv9ChdY/Q0USP0OET79EBA2/REOLfwRDij8Eg0l/BIMIvwRDB/9EQwd/RELG/0QCxj9DwoW/Q8KFPwPChP8DwoS/A4JEfwNCQ/9DAcN/Q8KEP0AAAD9V1VW/f////75+fn++Pf4/v////6srKv9AQAB/Q8IC/0NBgn9DQUI/Q0FCf0OBgn9DgUJ/Q4FCv0NBQj9DAUI/QsGCv0LAQP9A0q9/QBm//0AX/j9AWD6/QFi/f0GWur9PQtY/UMCTP1JBFn9KgIp/RcCEP0ZAhX4GgIU/xQC'
'~$b64_ico += 'EG8AAAAAAAAABAAAAAAAAAAAAAAAAP8AqgMAAAAAuAB1gu0Bmv/tAZr57wGa/fABmv3xAJv97wCY/f8Bp/2eA2X9FAIL/SUBF/0cAxH9FAQN/QcEBf04AyT9+gGg/fUBof0vAx/9BAQC/A0GCfwLBgf8CwYH/AsGB/wKBgf9DwoM/QAAAP1zcnL9/////vj3+P75+Pn+/////ba2tv0CAQL9DAkO/QsIDvwMCA/8DAkQ/A0JEfwOCRL8DgkT/A8KFPwPChb8EAoX/BALF/wQCxj8EQsc/REMHv0QDCH8EQ0l/BEPLP0QETX9DxI8/Q0URv0LFlP9CRlh/QYcdPwDIYv8ACOm/RI3xP3k6fj9///8/vf3+v7////+t8Hu/QAhr/0DJJf9Bh15/QkY'
'~$b64_ico += 'Yv0LFFH9DhJC/Q8QOf0QDi/9EQ0q/BINJfwSDCH9Egwe/RILG/0SCxn9EQsX/BAKFf0QCRP8DwkS/A4IEPwOCA/8DggP/A0HDvwMCAz8CwcL/QoICv3Ozc79/////vj3+f76+vr+//39/URCQv0CAAH9EAkM/Q0GCf0OBgr9DwYK/Q8FCv0OBQr9DgUK/Q4FCv0OBgv9DQIC/QgRLv0BXfb9AF78/QBd+f0BXfr9AGH//S0gfv1IAEP9RgRU/UUDSv0dAxX9GQMT/RgDE/0YAxL7FAUPMgAAAAAAAAACAAAAAAAAAAAAAAAAVQBVAwAAAAChAGY52QKN+/EBnf3wAZr98gGb/fQBm/31AZz99AGb/f8Cq/2HA1f9EAII/SACFf0XAw/9EQQL/RIE'
'~$b64_ico += 'Cv3PAof9/wCu/ZYCYP0ABAD9DwYK/AsGB/wLBgj8CwYI/AsGCP0LBwj9CgUH/REPD/3W1tb+//3//vn5+v75+Pn+/////WVkZf0AAAD9DwoP/QsIDPwMCA38DQgP/A4JEPwOCRD9DgkQ/Q8JEv0QChP9DwoU/RALFv0QCxj9EQsb/REMHv0QDCL8EQ4o/REQL/0PEjj9DhNA/QwVSvwJF1j8Bxpp/AQefPwEJpP9ABut/Zen5v3////98/T5/v////53jNj9ABWd/Qgih/0HG279ChdZ/QwUSf0PEj79EBA0/REOK/0RDSb8Egwh/BIMHv0SCxr9EQoY/RELFv0QChT9EAkT/RAJEfwPCRD8DggO/A0IDfwMBwz8DAcL/A8LD/wAAAD8cG9w/f//'
'~$b64_ico += '//74+Pj++Pf5/v////67urr9BAME/Q8IC/0OBgr9DwYK/RAGC/0RBgv9EAUL/Q8FCv0PBQv9DwUK/Q8GDv0PAAD9BjGH/QBi//0AW/f9Alv4/QBj//0bNKb9SAA8/UgET/1PA1P9MwMx/RYDEP0ZAxT7GQMT/xkCE9YAAAAIAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAA/wD/AQAAAALJAX7H9gGf//MBm/r2AZz99wGc/fcBnf33AZ399wGf/f8Bqv1yAkr9CwMG/R4DE/0YBA/9AAQA/YYCVv3/AKn97wGc/SwEHv0FBgP9DgYJ/AwGCPwMBgj8DAcI/QsHCP0PCgv9AAAA/VdVVv3////9+Pj4/vn5+f79/f397u/u/SoqKv0CAQL9DQoO/AsI'
'~$b64_ico += 'DPwMCAz8DQkO/A4JDv0OCA/8DwkQ/Q8JEfwPCRL8EAoT/BALFf0QCxj9EQwb/RAMH/wRDiX8EQ8q/Q8QMf0PEjr9DRNC/AsWUPwIGF39Bhxv/AYhf/wAGpX9PlfC/f39//35+fr9+/z//ThUv/0AGY/9Bx54/AgZZfwMFlH9DhNC/Q8ROv0QDzD9Eg4p/RINI/wSDB78Egsb/BEKF/0RChT9EAkT/Q8KEv0PCRD8DwkP/A8IDvwNCA38DQcM/AwHC/wNCQz8BQME/CMiIv3q6ur+/Pz8/vn5+f75+fr+/f///UdERf0DAAH9EgkO/RAGC/0QBgv9EgYL/RIFDP0RBQv9EQUL/REFC/0RBQz9EAQI/QwHFP0BUN/9AFz//QFX9v0AYf/9EUnK/UUC'
'~$b64_ico += 'Pf1GA0f9TgNM/VQDTv0hAhn9GAMS/RoDE/kaAxP+FwMSmwAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAD/AKoDAAAAALUCcHrxApv/9gCd+fYAnf34AZ79+QGe/fkBnv33AZ39+AGg/f8Bqv1rAkT9BQMC/RsEEv0LBAb9NQQh/fMCnv3/AKn9ngJo/QAFAP0QBgr9DQYI/AwGCPwMBwj8DAcI/AsGCP0OCAr9AgEB/a6trf3////9+fn5/fn4+f7////9ysrK/QwLC/0JBQj9DAkM/QwHC/wMCAz8DQgM/A4IDfwOCA78DggQ/A4JEPwQCRL8EAoU/BELFfwRDBn8EQwd/BENIfwQDif9EA4s/RARNf0OEzz8DBVG/AsXVfwJGmL8Bh1x/AMf'
'~$b64_ico += 'g/wFJJ79y9Lt/f///f3R1+79BySc/QMfgv0IHGv9ChdY/QwUSP0OEj39DxA1/REPLP0SDSX9Egwg/RIMG/0RChj8EAkV/REJE/0QCRL8EAkP/A8IDvwPCA38DwgO/A0IDPwMBgr8DAcK/AwICvwBAQH9tLS0/f////74+Pj++Pj4/v////6trKz9AwAB/RIIDf0QBgv9EQYM/RIFDP0SBQz9EwUM/RMFDf0TBQz9EgUM/RIGEP0RAAD9CCZq/QBf//0BVfb9AF3//QhS4P0+Ckf9SwE//UwESP1VAk79PQIz/RcDD/0bAxX9GgQS+xoDEv8UAg5WAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAH8AfwIAAAAAmQBeI9QBhfL5AJv+9QGa/fgB'
'~$b64_ico += 'nf35AZ/9+QGg/fkBn/34AZ79+QGg/f8Bpv1qAkT9BAMB/RsEEf0GBAP9rgJy/f8Bp/33AaL9OgIm/QMFAv0QBgr9DAYI/AwHCPwMBwj8CwcI/A4JCv0GAwT9IyEi/enp6f39/f39+fj5/vj4+P7////+pKKj/QAAAP0MCQv9CwgL/AsHCvwMBwv8DAgL/A0IDPwNCA38DgkO/A4JD/wPCRL8EAoU/BAKFvwRDBn8EQwe/BENI/0QDij9EBAv/Q8SNPwNEz38DBVI/AsYV/wIGWH9CiFz/QATev1mdLb9/////YCOyf0AEHn9CiBx/QkaYP0LFk/9DRNB/Q8QOP0QEDD9EQ4o/REMIv0RCxz9EQoY/RAKFv0QCRP9EAoR/BAJEPwPCA78DgcN/A4I'
'~$b64_ico += 'DfwNBwz8DQcK/AsGCfwOCg38AAAA/XV0df3////9+Pj5/vn5+f77+/v+8fHx/S0qK/0JAwX9EwgN/REGDP0SBQ39FAUO/RQFDf0UBQ79FAUO/RQFDv0UBQ79EwUM/Q8FDv0DTNP9AFf8/QBY/f0FV+39OBNX/UkANv1LA0T9VAJH/VcCSP0fAhb9GQMR/RoDE/wZAxL/FwMP5A4ADhIAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8AfwIAAAAAvgB1rfoBnf/5AJ76+QGf/fkBoP35AaH9+QGf/fkBn/34AZ/9+QGf/f8BqP11AUv9BAQB/QYEA/1OBDH9/QOm/f8Aov26AXb9BgUE/Q8GC/0NBgj9DQcI/QwHCPwMBwj8DAcI/RAK'
'~$b64_ico += 'DP0AAAD9V1ZW/f////34+Pj++vr7/vj49/7////9jIyM/QAAAP0MCQv9DAgL/AsHCvwMBwv8DQgM/A0HDPwOBw38DggO/Q4JEP0OCRL9DwkT/RAKF/wRDBv8EQwf/RANJP0QDyn8EBEv/A4SNvwNEz78DRVI/AsXVP0JG2D9BRpn/Q0kev1mdq39FS+L/QQZa/0KGl79CxdR/Q0URv0PEjz9EBA0/RAOK/0QDCP9EAsf/RELGv0QChf9EAoV/RAJEv0QCRD8DwkP/A4IDfwOBwz8DQgL/AwGCvwKBgn8DwoN/AAAAP1GRUb9+vr6/fn6+f76+vr++Pj4/v////12c3X9AAAA/RYKEP0SBgz9EwUN/RQFDv0VBQ79FQQO/RYEDv0VBA79FQQO/RUF'
'~$b64_ico += 'E/0WAAD9CyVr/QBa//0AVvz9Aljz/TEVXf1LADL9TQRE/U8CQP1eAUz9PAIu/RUDDv0aAxP9GgMR+RoDEv8WAQ6eAAAAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wBVAwAAAAClAGZN4AKP//wAofv3AJ/9+gGh/fkBoP35AZ/9+QGg/fkBn/34AZ799wGd/f8Ap/2GA1b9BgQC/QgEBP23AXb9/ACf/f8Bpv1nBEP9AAUA/REGC/0NBgj9DAcJ/A0ICfwNCAn9DQcJ/RALC/0AAAD9jYqL/f////329/f++vr6/vn5+f7////9gYCB/QAAAP0NCQv9DAgL/QsHCfwMBwr8DAcL/QwIDPwNCA39DgkO/A4JEPwPCRL8EAoV/BAL'
'~$b64_ico += 'GP0QCxz8EAwg/BANJvwQECv8DxEv/A4SNvwOFD/8DRZI/QsWUPwKGVz8Bhpg/QAMV/0HGWH9Cxpc/QwWUP0NFET9DxI9/RARNf0REC39EQ4m/RAMH/wQCxv8EQoY/RAKFf0QChP9EAkQ/Q8ID/wOCA38DggM/A0HC/wMBwr8CgYJ/A8KDPwAAAD9LSwt/erp6v38/f3++fn5/vf3+P7////+wL6//QsFB/0TBw39EwYN/RQFDv0UBQ79FgUP/RYFD/0XBBD9FwQP/RcEEP0XBRH9FwMN/RUHGv0FT9/9AFf//QJV8v0uGGD9SAAs/UsDQv1RAkD9XAJI/VYBQP0ZBBH9GgQS/RkDEf0YAxD6GAMR/hEDDkcAAAAAAAAAAwAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAA/wD/AW0ASAfBAXrR+wKi/vkAn/v6AaH9+QGg/fkBn/35AaD9+QGg/fkBoP34AZ399QGb/f8BqP2iAmn9BQMD/TkCJP7/AqX++QGf/eQClv0fBBT9CAYF/Q4HCv0NBwn8DQgI/AwHCP0MBwj9DQkJ/Q0JCf0GBAT9tLOz/f////749/j++/v7/vj4+P7////+h4eH/QAAAP0KBgn9DQkL/AoHCf0MCAr8DAgL/A0IDPwOCA38DgkO/A8JEfwPCRP9EAoV/RALGfwQCx38EA0h/BAOJvwPDyr8DxEv/A8SNvwNEzv9DRRC/AwWSvwMF0z8EBpO/A4YTPwNFkn8DRVD/Q8TPf0QETb9EBAt/REPKP0RDSL8EQsd/BEK'
'~$b64_ico += 'GPwQChX8EAoS/RAJEf0OCA/9DggO/Q4IDfwNCAv8DAYJ/AsGCfwPCg38AAAA/SUkJf3f39/9/////vj4+P75+fr+/////ejn5/0oIiT9DQMH/RcIEP0UBA79FQUO/RcFD/0YBRH9GAUR/RgEEf0ZBBL9GgQR/RkGFv0YAAD9CzCJ/QBe//0EVe79MRdc/UgAKP1KA0D9UgI//VUDQf1pAk79LwMg/RQEDv0aBBP9GQMQ+hkDEf8WAw/VAAAABwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/AKoDAAAAAKoAaGnnA5b//wGj+vkBn/36AaD9+gGg/foCof35AqD9+QGg/fkCn/33AZz98QCX/f8Bpv3DAn79FQMO/pkE'
'~$b64_ico += 'Zf7/AaT9+AGg/acBbP0BBQD9EAYL/Q0HCP0NBwj9DAcI/QwHCP0MBwj9DwkL/QkFBv0SERH9zMvL/f////329vf++/r7/vn5+f7////+mZmY/QcHB/0EAAL9DgsN/QoHCfwLBwr8DQgL/A0IDPwOCQ78DggP/A8JEf0PChP9EAsW/BALGfwQDB38EA0h/BAOJvwPDyr8DxAu/A8RMvwOEzf8DxQ5/A4WPfwPF0H8DxU8/A8UPPwQFDr9EBI0/REQLfwRDyn8EQ0k/RAMHvwQCxn8EAoW/A8KE/wPCRH8DwkP/Q0IDv0NCAv9DQgM/AwIC/wKBgn8DgoN/AAAAP0pKSj93Nzc/v////75+fn9+/v7/fr6+v38/Pz9UUtN/QUAAP0YCRL9FgUO/RYE'
'~$b64_ico += 'D/0XBBD9GQQR/RoEEv0bBRP9GwQS/RwEE/0cBhb9HgIK/RQPN/0AV/n9BVLl/TIUVP1JACn9SQM9/VACPf1UAj79aAJM/UoDNf0UAwz9GgMS/RkDEf0YAxD5GgMR/xgEDn0AAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAABiABED8EDe938BKb++gCe+/oBoP36AaH9+gGi/fkBoP35AZ/9+QKe/fcBnv32AZ398AGZ/f8Bpv3WAYz9TQEx/dABg/3vAZn9+wGi/WUDQf0ABwD9EQYM/Q0HCf0NCAn9DAgJ/Q0HCP0NCAj9EAoM/QYCA/0dGxv91dTV/f////739/f++vr7/vj3+P7////9v8C//SAg'
'~$b64_ico += 'IP0AAAD9DgsM/QwIC/wLBwn8DAgL/A4IDPwNCA38DgkP/A8JEf0QChT8DwsW/A8LGPwQDBz8EA0g/Q8NJP0ODij9EBAs/QwNKvwICST8CAoo/QgLLP0KDCv9Cwwp/RAQMP0QECz9EQ4n/REOJP0RDR/9EAwa/BALF/wPChX8DwkR/A8JD/wOCQ78DQgM/Q0IC/0LBwr8DAgK/Q0JDP0AAAD9Ozo7/ePk4/7////+9/f3/vr6+v34+Pj9/////W5rbP0EAAD9GgkT/RYFD/0ZBRH9GQUR/RoEEv0cBBP9HQQU/R0EFP0dBBX9HgQV/R4EFf0hAQ/9BkzX/QdP4f0yDkD9RgAn/UkDO/1RAjz9VgI//WIBRf1dAkD9GQMQ/RgDEP0ZAxD9GAMQ/BgD'
'~$b64_ico += 'D/0YAw7wFgAPIgAAAAAAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAArAJpcuUFl///AaL6+AGe/foBoP36AaH9+gGh/foBn/35AZ79+AGe/fcBnv30AZ397wKZ/fsBof3jApL9sAJu/e0Blv3vAZr96QGX/SoEHP0GBwP9EQcK/Q4HCf0NCAn9DQcJ/Q0ICP0NCAj9EQsM/QUBAf0gHh791tXW/f////729vf++/v7/vj4+P3////94uLi/U9PT/0AAAD9BgMF/Q4LDf0LBwv8DAcL/A0IDPwOCA38DgkP/Q8KEf0PChL9EAsV/RALGf0QDBz9EA0e/REQJf0HBR39NzdG/cPCxv2+vcL9urm+/cbG'
'~$b64_ico += 'yv1ycXv9AwMY/RIRKP0RDSL9EQ0e/REMG/0QCxj8EAoU/A8JEfwOCQ/8DggO/A0IDPwNCAv8DAcL/Q4KDf0HAwX9AAAA/WJiYv3z8/P9/////vj4+P37+/z99/f3/v////2HgYP9BQAA/RgJEv0XBRD9GQUR/RsFEv0cBRT9HgUU/R4EFf0fBBX9IAQW/SAEFv0gBBr9JAAC/Q84m/0NUdz9PQs9/UYAKP1HAjj9UAI6/VcCPv1hAkP9awFK/ScDGv0UAw39GQQR/RgEEP0YAxD4GgQR/xYDDZYAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wAAAf8AAAGMAFkUuQJ34fgEpf78AZ/7+QGf/foB'
'~$b64_ico += 'n/36AaD9+gGg/fkCoP34Ap799gKe/fUBnv30AZz97gGZ/fMBnv3xAZ396QGW/egBlf31AZ79wgF+/QwFCP0OBwn9DwcJ/Q0HCf0NCAn9DQgJ/Q0ICf0NCAn9EgwN/QUAAf0dHBz9y8rL/f////739/j++vr6/vj4+P3////9/////ZaWlv0ZGRn9AAAA/QsGCf0PDA38DAgM/A0IDPwNCA39DggP/A8JEP0PChP9DwsW/RALGP0QDBr9Eg8g/QMBFP1ISFP9/////f////3////9/////ZqYn/0AAA/9ExEi/RAMHf0QDBv9DwwY/Q8KFPwPCRH8DwkP/A4JDvwNCAz8DQcL/A4JDPwNCAv9AAAA/RUVFf2am5v9/////vz8/P75+Pn9+vr6/fj4'
'~$b64_ico += '+P7////+ioaH/QcAAP0ZCRL9GAUQ/RoFEf0cBRP9HQUT/B4FFfwgBRf9IQQW/SMEGP0jBBj9JAUc/ScACP0VH2T9EkG8/T8FLf1IACz9SQM6/VECOf1ZAT79XwFA/XIATf02AiT9EQQL/RoEEf0YBBD9GAMR/BgDEPwXBA/2FwULLAAAAAAAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAqgBVAwAAAACkAGRo2wSR//8Epfr4AJz9+gGg/foBoP36AaH9+QKh/fgCoP33Ap/99gKe/fQCnf3xAZv97gGY/e0BmP3tAZj96wGW/eUBk/34AaH9lgFh/QAGAP0RBwv9DQcJ/A0HCfwNCAn9DQgJ/Q4I'
'~$b64_ico += 'Cf0NCAn9EQsN/QcCA/0TEhP9s7Ky/f////75+fn++fn6/vn5+f75+fn+/////d/f3/1jY2P9BwUG/QAAAP0KBwr9DwwO/A0JDfwMCA38DQkN/A4JEP0OChL9DwsU/Q8LFvwRDhr8BAEP/UJCSf35+fr++Pj5/vb19v79/f3+j4+T/QAACf0TDxz8DwsY/RALF/0PCxT9DgoQ/A0IDvwMCA38DQkM/Q4KDv0NCQz9AAAA/QAAAP1OTk7919fX/f////34+Pj++fn6/vj4+f78/Pz9/////X58fP0HAAD9GQgR/RkGEf0aBBD9HAQT/R4EFf0fBBb9IQQX/SIEGP0lBBn9JgQa/ScEHf0sART9IhRC/R4tjv09ASf9RQEt/UsDOP1QATn9WAE+/V0B'
'~$b64_ico += 'Pv1yAEv9SQEw/RADCv0ZAxD9GQQP/RgEEP0YAxD5GQQQ/xYDD6gAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/AAABfwB/ApkAZgqzAm/R8wei/v0Bovv5AaD9+gGh/fkBof35AaH9+QGh/fcBoP32Ap399AKc/fIBm/3xAZn97QGX/ewBlv3rAZb96gGX/eQBlP37AaT9bgJI/QAGAP0SBwz9DgcJ/Q4ICf0OCAn9DQgJ/Q4ICf0OCAn9EQwM/QoGB/0FAwP9ioiJ/f////39/f/+9/f3/vr6+/74+Pn9/////f////3IyMj9VVVU/QkICf0AAAD9BQIF/A4KDvwPCw/8DgoP/Q4J'
'~$b64_ico += 'EP0NCRD9DgoS/BENFvwDAAn9RENG/fz9/f75+vr+9vb3/v////6RkZT9AAAC/BIOGPwPCxT9DgoT/Q4KEPwOCQ/8DgoO/A8LD/wKBgr9AAAA/QAAAP0/Pz79srKy/v////7////++Pj4/fz8/P339/f9/////fj4+P1pZmX9BQAA/RsIE/0aBhL9GwUS/R4EFP0fBBX9HwQW/SIFGf0lBRv9JgQb/SkEHP0qAx39LQMa/SsIL/0rGmH9QwEp/UYBL/1KAjb9UgE6/VkBPv1fAj/9dQFN/VgBOf0RAwn9GAQP/RgED/0XBA/9FwQP/RcED/sWBA/7FQQMPAAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAD/AFUDAAAAAKgAZlXLBIb//Qmv+vkAn/36AaL9+QGh/fkBof35AaD99wGd/fYBnP31Apz98gGc/fEBm/3vApn97QGX/esBl/3qApf96QGW/ecClf3xAZ/9SwMx/QAHAP0TBw39DgcJ/A4ICfwOCAn9DggJ/Q4ICv0OCAn9EAoL/Q4JCv0AAAD9WFdW/ejn5/3////9+Pj4/fn5+v76+fn++fj4/f////3////9zM3M/Wprav0bGhr9AAAA/QAAAP0GAwf9DAkO/RANEf0QDRP9EQwU/QIABv1EQ0X9/P39/vr6+v729/f+/////pKSk/0AAAD9EQ0V/A8LE/wSDRT8EAsR/AoHCvwBAAL9AAAA/QsJCv1OTk/9sK+w/f39'
'~$b64_ico += '/f3////++fn5/vn6+v75+fn++Pj4/f////3f3d39RD1A/QYAAP0cCRT9GgUS/RsFE/0eBRT9IAQW/SEEF/0kBBn9JQUa/SgFHP0rBB39LgMe/TECIf00BCX9Ngg6/UIAK/1IATL9TgI4/VYCO/1cAT79XgE+/XIBSf1iAT/9FwQO/RYEDf0YBA/9FwQP/RcED/0WBA/5GAQQ/xQDDqMAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AH8CvwC/BKgAZ73kC53//wmt+vkAnv36AaL9+gGh/foBoP34AZ799wGe/fYBn/3zAp398QKc/fACm/3vApr97QGZ/esB'
'~$b64_ico += 'mP3qAZj95wKW/esCmP3rAZr9OQUm/QEHAP0TBw38DggJ/Q4ICv0OCAr9DgkK/Q4ICf0NCAn9DgkK/BEMDf0AAAD9JyYm/ba2tv3////9/////ff3+P76+vr++vr6/fn4+f3////9/////ejp6P2hoaH9VlVV/RwbHf0EAwX9AAAA/QAAAP0NCg/9AQAC/URDRP39/f3++vr6/vf39/7////+kZGR/gAAAP0RDRL8BAEF/AAAAPwAAAD9EA4Q/Tw8PP2CgoL+z8/P/v////3////9+vr6/fj4+P36+vr+9/f3/v////3////9r6ys/SYcHv0LAAP9HAoU/RoFEf0cBBL9HgUV/SEEFv0jBBf9JAQY/ScEG/0qBBz9LAMd/S8DH/0yAiL9OAMl/T0D'
'~$b64_ico += 'LP1EAS39RwEz/U4CN/1VATz9YAE//WUBQP14AU79ZgFC/RYDDP0UBAz9FwQP/RYEDv0WBA79FwQP/BcED/wWAw7zEwAGKAAAAAEAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8AfwIAAAAApgBoMbcBc/b0Dqz8/QWo/PkBoP37AqL9+gGg/fgBn/33AZ799gGf/fUCnv30Apz98gKc/fACnP3vApv97AKZ/esCmP3pApj95QKV/e4Bmv3gAZT9LgUf/QMHAf0SBwz9DggJ/Q4HCv0OCAr9DggJ/Q4JCf0OCAn8DggJ/BINDvwIAwP9AwAA/WJgYP3g39/9/////v39'
'~$b64_ico += '/f749/j9+fn6/fj4+P34+Pf9/////f////3////96urq/bu7u/2OjY79WFdY/RAND/0AAAH9Q0ND/fz8/f76+vr+9/f3/v////6SkpH9AAAA/QsHC/06Nzr9e3p7/aenp/3Z2dn9/fz9/f////7////++fn5/vf3+P75+fr+9/b3/vz9/f7////94eDg/WJdXv0KAAL9FAIL/R0JFf0aBRL9HQQT/R4EFf0hBBb9JAQY/ScEGv0oBBv9KgMc/S4DH/0xAyH9NQMi/TgCJv09Air9QgIu/UkCNP1QAjn9WAI9/V4BQP1kAkH9fAFQ/WkBRP0YBA79EwMM/RcED/0WBA79FgQO/RYEDvwWAw75FwQP/xMDDI8AAAAAAAAAAwAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAqgMAAAAApgBmhNAFiP//Erf6+gSj/foBof36AaH9+gGh/fgCn/33Ap799wKe/fUCnf3zAp398gKc/fACm/3uApr97AKY/eoCmP3pApf95AGT/e0Bmf3bAZL9KQUb/QIHAP0TBwz9DgcJ/Q4ICv0OCAr9DgkJ/A4JCvwOCQr8DgkJ/BAKDPwQCwz8AAAA/RoXF/2HhYb97e3t/v////3////+9/f3/fj4+f34+Pj+9/f3/fj4+P3//f39/////f////3z8/L9GRgY/QAAAP1ERET9/P39/vr6+v739/f+/////pOTk/0AAAD9AAAA/Z2d'
'~$b64_ico += 'nf3////9/////f////36+vr++Pf4/fn5+f34+fn9+Pf3/v////3////98fHx/Y+LjP0jGRv9CQAA/RoIEv0aBxL9GwUS/R4EFP0eBBX9IQQX/SQEGP0nAxr9KgQc/SwDHv0tAx79MAMh/TYDJf06Ayb9PgIq/UECL/1JAjT9UQE5/VoBPf1iAUH9ZwJE/YECU/1jAkD9FAQL/RIEC/0WBA39FQQN/RYEDv0WBA79FQQN+xgEDv0WAw7mFQAKGAAAAAEAAAACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wD/AX8AfwKqAH8MpgBm094KmP//FLf7+QOg/foA'
'~$b64_ico += 'oP36AaH9+QKg/fgCn/33AZ399gGe/fQCnv3yAZz98AKb/e8Cmv3tApj96wKY/eoCl/3oAZb94wGR/fABmv3ZAZL9LQUf/QEHAP0TBwz9DggJ/A4ICvwPCQr8DgkK/A4JCvwOCQn8DgkK/A8JCvwTDQ79CgYH/QAAAP0mJCT9i4qK/efm5/7////9/////fv6+/739/f+9/j4/fj4+P339/b9+/v6/eLh4f0dGRv9AAAA/UVERP39/f3++vr7/vb29/7////+kZKR/QAAAP0BAAD9l5eX/fz8/P309vX9+vr6/fj4+P339/j9+/v7/v////7////96+rr/ZOQkP0uJyj9BQAA/RQCCv0cCRT9GQUQ/RsFEv0dBBP9IAQV/SEEF/0kBBn9JwQa/SoD'
'~$b64_ico += 'Hf0sAx79LwMg/S8DIvw0AiX8PAMo/T8CKv1BAi/9SQI0/VICOv1ZAj79YQFA/WsBRf2EAVT9WAE4/REECf0TBAz9FQQN/RUEDf0VBA39FQUO/RQEDf0WAw76FwQP/xQCDWIAAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/wB/AgAAAACgAGI+rABo+fARqfv/Gbj8+QOg/foAn/36AaH9+gGg/fgBn/34AZ/99gGe/fQBnf3yAZz98AGb/e8Cmv3uApr96wGY/ekBlv3pApb95AKT/e8BnP3hApr9NgUm/QAGAP0TBg39DggJ/Q4I'
'~$b64_ico += 'Cf0OCAr8DggJ/Q4ICvwOCQr8DwkK/A4JCvwPCgv9Eg0O/QgEBP0AAAD9Hhsb/W9tbf3DwsL9+fn5/f////3////9/////fn5+f37+/v94uHg/R8bG/0AAAD9RENE/f39/f76+vv+9vf3/v////6RkZD9AAAA/QYAAf2dmpv9/Pz8/vX09v7////9/////f////35+fn+xcTD/nNvcP0lHR/9BQAA/RABCP0bCRP9GQYR/RkFEf0bBBP9HgQU/SAEFf0jBRf9JgQa/SgEHP0rBRz9LgQf/TEDIP0zAyL9NQMm/DsCKvxAAiz9RAIv/UoCNP1SAjn9WgE+/V8BP/1uAUj9hAFV/UcDLf0KBAX9FAQN/RQEDf0TBAz9EwQM/RUEDf0RBQr9IQQV+hkE'
'~$b64_ico += 'EP8VBA2/AAAAAgAAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAqgBVAwAAAACYAFqBuQJz//sTuPn7GrP9+QOg/foAoP36AqH9+QGg/fgBn/33AZ799gGe/fQBnv3yAZv98AKa/fACm/3uApr97AGY/esCl/3pApj95QKT/e8Bm/3oAZ39RwQy/QAHAP0RBwv9DgcK/Q4ICf0OCAn9DggK/A4JCvwOCQr8DgkK/A4JCfwOCQr9EAsL/RINDv0LBQb9AAAA/QkGBv03NDT9eXh4/bm5uf3p6On9+/v7/f////309PT9GxgY/QAA'
'~$b64_ico += 'AP1FRUX9/f39/vr6+v729/f+/////pGSkv0AAAD9AAAA/aempv3////9+fn5/efn5/27u7v9gnx9/Ts1Nv0OBQj9BAAA/REDCf0bChP9GQgS/RkFEP0bBRL9HQUS/R4EFP0hBRb9IwUY/SYFGv0pBBz9LAQe/S8FIP0yAyL9NgMk/ToCJv09Ayr9QQMt/UUCMf1NAjb9VQI6/VoCPf1hAj/9dgFO/XMBS/0vAxz9CgQG/RUEDP0TBAv9EgQL/RIEC/0VBA39CQQF/S8DIPwyBCL8EgML9BsAEC4AAAAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAD/AAABfwB/AsYAjQmUAFjMxwSE//8cvvr5ILP9+gWj/fkAn/36AqL9+QGg/fgCn/33AZ/99wGf/fYCnf3yApz98QKc/fABm/3uApj97AKZ/esCmP3rApj95gGU/e0BmP32A6X9ZgRH/QAFAP0OBwn9EAgL/Q4ICf0OCAn8DgkK/A4ICfwOCAn8DwkJ/A4JCvwOCQr9DgkK/RALC/0SDg79EAsL/QYBAv0AAAD9BgQE/R0aGv1DQUL9cm9v/YWEhP0WEhP9AQAA/UREQ/38/P3++vr6/vb29/7////+k5KT/QAAAP0HBQX9VlVV/XhzdP1HQ0P9HRga/QcCBP0DAAD9CwEE/RYIDv0ZCxH9FwcQ/RkGEP0aBhH9GwUS/R0F'
'~$b64_ico += 'FP0fBRX9IQUV/SMFF/0nBRr9KQQc/SsDHf0vAx/9MgMi/TYCJP07Aif9PgIq/UMCLv1JAzP9TwI3/VYCO/1aAT39aQFE/XwBUf1dAjv9FwQN/QoEBv0UBAz9EQQK/REEC/0SBQv9FgQO/QcFBP0wAx79VgI7+hMEDP8ZBBF3AAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AH8CAAAAAJ4AZi2TAFfx0QmQ/P8jw/v5Irf9+gim/foAoP36A6L9+QKi/fgBoP34AZ/99wKf/fYDn/3zAp398QGb/e8C'
'~$b64_ico += 'mv3uApr97QKa/esCmP3qAZj96AKV/ewBl/38Aar9jAVj/QcGBP0IBwX9EgcN/Q0HCfwNCAn8DggJ/A4JCvwOCQn8DQgJ/A4ICfwOCQn8DgkK/A4JCv0OCQr9EAsM/BIODvwQCwz8CgUG/QQAAP0AAAD9AAAA/RALDP0EAAD9Q0JD/f38/f76+vr+9vb3/v////6Tk5P9AAAA/RMMD/0CAAD9AAAA/QkAAv0PBQj9EwkN/RcLEf0WChD9FgcO/RYGDv0YBg/9GQYR/RsFEv0cBBP9HQQV/SEEFv0kBRj9JQQa/SgEGv0rAx39LwMf/TIDIv03AyX9OwIo/T0CKf1CAi79SAIy/VACOP1XAjz9XgE+/XMBSv10AUv9OgMk/QoEBf0OBAj9EgQL/REE'
'~$b64_ico += 'CvwRBAr9EQQK/RUFDv0EBAP9KwMb/YwCW/ohAxT/FQINvj8APwQAAAADAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACqAFUDAAAAAJACW1+RAFn/4BCf+v8kw/34Kbv9+hCr/fkAn/35AqL9+AGg/fkBoP34AqH9+AOg/fYCnv30Apz98gKc/fACm/3vApr97gKa/ewBmf3sApn96gKY/ekClP3/A6v9vQaF/SMGGv0ABgD9EQcM/Q4HCvwOCAn8DQgK/A0ICfwNCAn8DQgJ/A0JCfwOCQn8DgkJ/A4J'
'~$b64_ico += 'CvwOCQr8DgkJ/A0JCvwPCwv8EQwN/RENDf0RDA39EAwM/QIAAP1DQkP9/Pz8/vr6+v729/f+/////pSVlf0AAAD9EAsN/REKDPwUDA/9FAwO/RQKDv0UCQ39EwcN/RUHDf0WBg79GAYP/RoGEf0cBRL9HQUT/R4EFP0gBBX9IgQY/SUEGv0nBBv9KgQd/S4DIP0zBCP9NwQl/TwDKP0/Ayz9QgMu/EoCMfxQAjf9VgI6/WgBRv1xAUv9UAIz/RcEDP0IBQT9EgUK/REFCv0QBQn9EAUK/BIFC/0VBQ39AgUA/TYDI/2wAXf7OAMj/RIDCu0nABonAAAAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACqAFUDAAAAAIQAUY2VAVn/6xao+f8kwf35LL39+hev/fkAoP36AaH9+gKi/fkCof35AqH9+AKf/fYCnv30Ap398wKd/fECm/3vApn97QGY/e0BmP3uApr97gKa/egBk/38AqT95Aei/VQHP/0ABgD9CgcH/REHDP0MBwn8DAgI/A0ICfwNCAn8DQgJ/A0ICfwOCQn8DggJ/A4JCfwOCQn8DgkJ/A4JCfwOCQr9DgkJ/Q4ICf0QDAz9AQAA/URDQ/39/Pz++vn7/vf39/7////+lZWV/QAAAP0RCw39DwgL/BAIC/0RCAv9EgcM/RMH'
'~$b64_ico += 'DP0UBw39FQcO/RcGD/0YBhH9GgUS/R0FE/0eBBT9HwQV/SIEF/0lBBj9JgMZ/SkEHP0tAx/9MgMh/TcDJf08Ayj9PgIr/UMCL/1JAzP9UAI3/WECQf1sAUb9WgI6/SUEF/0GBAP9DAQH/REECf0PBQn9DwUJ/RAFCf0UBQ39DQUI/QUFAv1RAzj90gGP/F8DQPoNBAf+JQMZUQAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8AAAGqAFUD/wC/BIAATLiYBFz/8hu1+f8k'
'~$b64_ico += 'wf35Mb/9+yS2/foEo/37AKH9+gKj/foCov35AqH9+AKh/fcCoP32Ap/99AKc/fIBm/3xAZr98AKZ/fACmv3vApr97wGZ/esClf32AZ/9/wa0/ZwKdv0ZBxT9AAYA/Q8HCv0OBwr8DAcJ/AwICfwNBwn8DQgJ/AwICfwNCAn8DAgJ/A0ICfwOCQn8DggI/Q0ICf0OCQn9DgkJ/RALDP0CAAD9REND/f39/f36+vv+9/b3/v////6VlZX9AAAA/RELDf0OCAv9EAgL/REHC/0SBgv9EgcM/RUHDv0XBg/9GAUQ/RkFEf0bBRP9HQUU/R8EFP0iBBb9JAQY/ScEGv0qBBz9LQQe/S8DIP0zAyL9OwMm/T8DK/1AAi39RwIz/VgCPv1iAkP9VQI3/SoD'
'~$b64_ico += 'Gf0JBQT9CQQF/RAECfwPBQj8DwUI/Q8FCf0SBQv9EQUK/QIEAP0XBA/9gQJW/eQBmv6CAlf5DwMH/yIBFIcAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP8A/wEAAAABlgBoFnoARtWXBV//9R65+v8mwf35MsD9+yy+/fsNqP77AKH9+gKk/foDpP35AqL9+AKh/fgBn/33AZ399QKe/fQBnf3zAZz98gKa/fECmv3wApv98QKb/fECm/3zAZr9/wSy/d0K'
'~$b64_ico += 'o/1XCkT9AQUA/QUFA/wQCAz8DQcJ/AwHCPwLBwn8CwcI/AwICfwMBwj8DAgJ/AwICfwNCAj8DQgJ/A0ICfwNCQn8DwsM/AIAAP1DQ0P9/f39/fr6+v729vb+/////ZWVlf0AAAD9EQsN/Q4HCv0QBwv8EQcL/BIGC/wSBg39FQYO/RcGEP0YBRD9GwUS/RwFFP0eBhT9IAQW/SMEF/0mBBn9KAQa/SwEHf0wBCD9NAMi/TcDJf09Aij9RAIv/VECOP1UAjj9RAIs/SMEFf0JBQX9CAUE/Q4FCP0PBQj9DgUI/Q8FCP0RBQr9EgYK/QYFAv0HBAT9TwI1/bMBdv3cAJT9mwJk+hsDD/8cAhG0PwA/BAAAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8AfwIAAAAAiQZbJ3EAQOeRB1z/9iK7+/0nwP35MMD9+zfE/vsftP36AaT9+gCi/foDo/36AqH9+QGg/fkCn/34Ap/99wGe/fYBnv32Ap799AGd/fICnf3zApv98wKc/fUCnf3zAZn9/wGl/f8MvP2wFIj9Lwkl/QAFAPwJBwb8EAcL/AwGCfwLBwj8DAcI/AwHCPwMCAj8DQgJ/A0ICfwMCAn8DAgJ/AwICfwPCwz8AgAA/URDQ/36+vr9+Pj5/fb2'
'~$b64_ico += '9v3////9k5OS/QAAAP0SCw39DwcK/RAGCvwRBgv8EgYM/BQGDf0VBQ79FgUP/RgGEP0aBRL9HQUS/R8FFf0hBRb9JAQX/SYDGv0qBBv9LAMe/TEDIP06Ayb9QgMr/UMCLv0/ASr9LwIe/RcDDf0HBAP9BwQE/Q0ECPwOBQj9DQUI/Q8FCf0RBAr9DgQI/QQFAf0FBgP9PQQo/aICbf3WAZD91wCQ/akBcfohAxP/GwMP1jMAJhQAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAKoAVQMAAAAAfwRROGsAPPCNCFr+9SO7+/8qwv35Mb/9/D7I/fsxwP36Dqr9+gCf/foCo/36A6T9+gKi/fkCof34AaD9+AKg/fcCof32AqD99QKd/fQCnP30AZ399QKd/fYCnv32Ap399gCd/f8HtP3zE7H9ihBm/RoGFP0AAwD9CgYH/Q8HC/wLBgj8CwcI/AsHCPwMCAn8DAgJ/AwICfwLCAn8CwgJ/A8LC/wBAAD8RUVF/f////3////9/////f////2amZn9AAAA/RILDv0PBgr8EAYK/BEGC/wSBgz9FAUN/RQFDv0WBQ79FwUQ/RkFEfwbBRL8HwUU/SIFF/0kBBj9KQQb/TAEH/00BCP9NgMk/TMD'
'~$b64_ico += 'If0pAxr9GgQQ/QwEB/0GBAP9CQQG/Q0ECP0NBAj9DgQH/A8ECP0PBQj9CAUE/QAFAP0MAwb9QwMs/ZoBZv3VAI/90ACL/dIAjP26Ann7LgQc/xoDD+gwAB4qAAAAAAAAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD8APwQAAAAAdANNSGYAPPaJClj98iS6+/8txf35McD9+z7J/ftBy/36JLb9+gSk/fsAo/36A6T9+gOk/fkC'
'~$b64_ico += 'ov35AqP9+QKi/fgCof34AqD99wKf/fcBnv32Ap/99wKg/fgCof34AqD99gCc/fwDpP3/D7z94xet/XEQWf0PBAv9AAQA/AkHB/wPBwv8DAcJ/AsHCPwLBwj8CwgI/AsICPwLBwj8DAgJ/AkEBvwZFxf8V1ZW/VlXV/1WVVT9W1tb/TUyM/wIAwT9EAgL/Q8GCvwQBgr8EQYM/RIGDP0TBQz9EwUN/BUFDvwYBRD9GQUR/B0FE/wgBRX9IwQX/SUDGP0lAxj9JAMW/R0EEf0TBQr9CgQF/QcEBP0JBQX9DQUI/Q8ECf0QBAn9DwQJ/QwEBv0FBAL9AAQA/QUEA/0lBBn9ZQND/qwBcv7WAI791wCO/cUAg/3QAIv9tgF5+zEDHP4cBBDyLgAiPAAA'
'~$b64_ico += 'AAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8APwQAAAAAdwNKT2MAOfh9B0/+7CO0+/8ux/33MsH9+zzJ/ftHz/37PMf9+hix/foAof37AKP9+gSl/foDpf36AqX9+gKi/fkBov35AqL9+AKf/fgCn/34AqD9+AKg/foCoP36AqH9+QKh/fcCof3/Ca/9/xPD/dYXpP1qEFP9EQUN/QAEAPwIBwb8DgcL/AsG'
'~$b64_ico += 'CPwJBgf8CgYH/AoHB/wKBgf8CwcI/AcEBfwAAAD8AAAA/QAAAP0AAAD8BQAC/A8HCvwPBgr9DwYK/RAGCv0RBgv9EQYL/REGC/0SBQv8EwUN/BUFD/wXBRD8GAUQ/BcFD/wWBQ39EwQL/Q8FCf0MBQf9CwUH/Q0FB/0MBAj9DQQH/QoEBv0GBAP9AgQA/QAEAP0AAwD9DAMH/SsDHP1bAj79lAFi/cEAfv3SAIn9zQCH/ccAhP3DAYL91wCO/bUBd/wwAh39GwMQ+CsDHU0AAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8APwQAAAAAcwNKUl0BNfZwBkX/4yOr+v8xy/34NcL9+jvH/fpDzv37TdL9+zvG/fsTrv37AKP9+gGk/fsEp/36A6T9+gKj/foCov36AqH9+gKh/foCof36AqH9+gGj/foCpP36AqT9+wOl/fkDpP34BaT9/w+1/f8axP3YG6n9bRBW/RMFD/0AAwD8AwUC/AwGCfwLBQj8CQYH/AkGB/wJBgf8CwcI/A8LDPwPCgz9DwoM/RAKDPwPCAv8DgYJ/BAGCvwQBQv9EwYN/RcFD/0YBRD9GAUQ/RYFDv0UBQ38EQUL/A8F'
'~$b64_ico += 'CvwMBQn8CQUG/QYFBPwGBQP8BQUD/QQEAf0DBAH9AwQB/QUEAv0JBAb9EQMK/SAEFf04Ayb9VQM6/XgCUP2cAWX9ugB5/ccAgf3GAH39vwB4/bsAd/3AAH39wQCA/dYBj/2pAW/7LAIZ/iECE/sxAh1XAAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD8APwQAAAAAbgdGRV0B'
'~$b64_ico += 'Ne5jBDr/zR+Z+f8xy/34NML9+TrI/ftBzf38TdP9+0rT/foxw/36Dqv9+gCh/foCo/36BKT9+gOk/fsCpf36A6P9+wKj/foCo/37A6T9+wOl/foDpf36A6b9+wOm/fsEpv34BKX99wmn/f8TuP3/GcX93xip/X4QX/0kBh39AAIA/QACAP0IBQb8DAUI/AoFB/wJBAf8CQUG/AoGB/0LBgj8DAYI/A0GCfwNBQr8DwUK/RAFC/0TBQ38FwQP/B0EE/0lBBn9LAQd/TIEIv0zAyT9NQMl/DcEJvw2BCb9OAQn/ToEKPw/Ayr9RAMu/UsDM/1ZAjv9aANF/XUDTv2GAVj9mgJk/aQCa/2rAW79rAJt/akBav2oAGr9qgBp/bEAbv27AXf9vgB5/bwA'
'~$b64_ico += 'ef3UAY39lgNh+iYCFf8kAhT3LQAbVAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD8APwQAAAAAagRFN1gBNONUAC//sRmE+f8yy/38Ncb99znG/fs9y/36Qc/9+0/X/ftP1f37M8H9+xGt/foAof36AaL9+gSl/fsEpv37A6X9+wOm/foEpv37A6b9+gSm/fsE'
'~$b64_ico += 'p/36A6b9+gOl/foDpf36BKf9+Qmo/fcMqv3/E7T9/xrD/e8duP2iFnz9RQk4/QcCBfwAAgD8AAMA/AgDBvwLBAj8CgUH/QkFB/wKBAf8CwQI/A0FCfwOBAr9EAUL/RMFDfwVBA78FwQQ/RsEEv0fBBT9IwQY/SkDHP0wBCH9OgMn/UIDLP1KAzL9UAI2/VYCO/1fAkH9ZgJF/WwCSP1xAkr9cwJM/XcBTf18AU/9gwBR/YkBVv2RAVv9mgFg/aQBZ/2qAWv9rwFu/asAa/25AHP90wKL/YICVfolAhP/KwIa8C0DG0kAAAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMAAAAAZAA8JlcBNNBMACr/iRJh+fEvwP3/Ncv9+DfE/fo9y/37QM/9+0fT/ftQ1/37TNP9+i/A/foSrf36AqT9+gGk/foEpv36Baj9+gWp/foFqP37BKf9+wSm/foEpf36A6X9+gOl/foEpv37B6n9+gmq/fkKqf32D6r9/Raz/f8cwf3/G8H9yhWb/XYNW/0pBSD9AQEB/QABAP0AAgD9BwMF/QwDCfwMBAj8DQQI/A4E'
'~$b64_ico += 'CfwQBQv8EwQM/BQEDv0YBBD9HAQT/R8DFP0gAxb9JAQY/SgEG/0rAx79MAMg/TUDIv06Aib9PAIo/UQCL/1NAjX9UwE5/VoBPP1kAkH9bQJG/XMBSv19AU/9hQFT/YwAVv2UAV39nQFj/Z4AY/2fAGL9wgaA/cgJjP1dAjz5HwER/zACHOE1BCM5AAAAAD8AAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMAAAAAWQAzFFgCNbBIACn/YQlB+tQmovv/Nc/9+jfH/fk8yP36P839+j7N/ftC0P37SNP9+kfQ/fw3xf37HLX9+gmo/foDpv37Baj9+wap/fsGqP37Baf9+gWn/foEpv37Bab9+wWn/fsGqf37CKr9+wep/foJqf35Dqv99xGs/fkVr/3/GLr9/xvE/fMYtv26Fo79bg9V/SkFIP0EAQP9AAEA/AACAPwHAwT8DQMJ/BMEDfwUBA38FQQP/RcDD/0aAxH9HQMT/R8DFv0jAxj9JgMa/SsDHf0wAyD9NQMj/TsDJ/0/Ayr9QwIu/UoCM/1QAjf9VgI6/V0CPv1nAkH9cAJI/XcB'
'~$b64_ico += 'TP2AAVD9hQFS/YQAUP2LAFP9qwdw/dwRoP20EYD8QAUo+icBFv8xAR3OKgccJAAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAVQMAAAAAAAAAAVcDN4ZIASr/SAIq/58bd/n6NMf9/zjO/fc3xP36Osj9+z3K/fs+'
'~$b64_ico += 'y/36P839/ETP/ftEzf36N8X9+yO4/foRr/37CKr9+wap/fsGqf36Bqn9+gap/foGqP36Bqf9+gan/fsIqv36B6r9+gmp/foMq/36D639+hKu/fgUrv32Fq/9/Bez/f8cv/3/Hsf99Bu4/cIVkf2ADmD9RQc2/RQDEP0DAQL9AAEA/QACAP0KAwb9EQML/RkEEf0eAxX9IgMX/SUDGf0nAhv9KgMd/S8DIP00AyP9OQMm/UADK/1CAy79RwIx/U8DN/1VAjr9VwE7/VwAPP1jAD79ZQA+/W4ARP2HBFX9pwlv/eIWo/3oHLH9gQ9c+ikAFfwxARz/NgEipDgAHBIAAAAAAAAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH8AAAIAAAACAAAAAFgDNVFMAi3lOwAh/2QMRPrSKqT8/zbP/f01xv33N8P9+jnG/fs6yf36Ocf9+zjH/fs6yP37Osf9+zTF/fsrvv37Hbb9+xCv/fsKqv36CKr9+geq/foIqv36Can9+gqq/foKqv36Car9+gur/foOrf36EK79+hOu/foU'
'~$b64_ico += 'r/36FLH9+BWy/fcXsv38GLb9/xu+/f8bxf3/Gb/95Bis/bYWi/2EEWT9VgpD/TAGJP0aBRP9EQMK/QwBB/0LAQb9DgEI/RMBDP0YAQ/9IAIU/SUCGP0pARv9LgEc/TIBIP0zACL9NwEj/UIAKv1TATX9YwRC/X4HVv2oD3b9zBSS/fQVtP3/Hsj9wxuS/UgFLPkkABH/NgIh+TYCHnYAAAAAAAAAAAAAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVAFUDAAAAAEgHKyNMAi+zPwAj/0ECJv6SGGv56zC6/f80zf37McL9+DLB/fozxP37M8X9+jLD/fowwv37L8L9+zDB/fovwf37KL/9+yC4/fsXsv37EK/9+g2t/fsNrP37DKv9+gur/foLq/36Dqz9+g+u/foPr/36Eq79+hGu/foTsP36FbH9+hWz/fkVs/34FrL99hey/foZtP3/Gbr9/xrB/f8cxv3/GsP99hi4/eEXqP3EFZP9qRN9/ZMRbP19DV39awxQ/WILSf1dC0X9XwpG/WQM'
'~$b64_ico += 'Sf1sDE79ew1a/ZEQav2jEnb9uROH/dUWnf3sG6/99xi3/f8bwf3/IMv94huq/XMLTvosABb7NwAe/zsCI884BB47AAAAAH8AAAIAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AABVAAADAAAAAAAAAABLBC9sRQIr6zkAIP9MBzH7rR6D+/gswP3/Lcn9+y3B/fctv/35LcD9+i3A/fssv/36Kb/9+ia+/fskv/37Jb39+yK6/foeuf37GrX9+xWy/fsSsP37EK79+g6t/foOrP36Dq79+g6u/foQrv36Ea/9+hOv/foTsP36E7D9+hay/foXs/36GLT9+hm2/fkYtP33F7T99he0/fgYtP38Gbf9/xm7/f8av/3/GsP9/xvF/f8bw/3/GsD9/xrA/f8avv39Gb79/xu+/f8Zv/3/F8D9/xrE/f8cxv3/GsH9/Ra5/f8Yuv3/HsT97Ruy/ZQSavxABSb6LwAY/zsCI/87ASSSMwAiDwAAAABVAAADAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB/AAACAAAAAgAAAABMBiwoSAIssD8BJf82AB3/Vwg6+rQbh/v4LMH9/yzJ/fwov/33KLz9+Se+/fomv/36Jb/9+iK9/foivP36Ibr9+h64/fsc'
'~$b64_ico += 't/37GbT9+hez/fsVsv36E7D9+hCt/foPrv36EK/9+hCu/foRr/36E7D9+hOx/foSsP36FrH9+hi0/foYtP36GLT9+he1/foXtf36GLX9+hm2/foauP35Gbb9+Bi2/fcZtf33F7P99xay/fcWs/34FrT9+Re0/fkYtP35F7T9+Ra1/fgVtf30FLP99Bey/fsauP3/G8D98hu0/aoXfPxPCDT5KAAV/zkBIf9CAijFPAAlRAAAAAAAAAAAVQAAAwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVQAAAwAAAAAAAAAATAMrTUMCKMk5ASH/NQAd/1kKPvqrGoD78CS1/f8nx/3/JsP9+SO9/fchu/35ILv9+iC6/foeuf36HLj9+hu2/foZtP36F7P9+hay/foVsv36FLH9+hOx/foSsf36E7H9+hSw/foTsf36ErH9+hGx/foTsf36FrT9+xi0/fsYs/36F7P9+he0/foXtP37Gbb9+hm3/fsZ'
'~$b64_ico += 't/37Grf9+hq2/foYtf36GLX9+he2/foXtv36GLf9+hm3/fkZtf33FrP9+Ra0/f8YvP3/HMH97B2x/acWefxSCDb5LAAW/zoAIf9AAibmPgIiblUAAAMAAAAAVQAAAwAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAIAAAAAMwAABUkFLWVEAirYOQAf/zIAG/9QBjP7lxNt+tkhpf3/JMP9/yLG/f8gvv35Hbb99hm1/fgZtf36GrX9+hm1/foYtP36F7T9+haz/foVs/36FLP9+hOy/foVsv36FLL9+hSy/foTsv36ErL9+hSz/foWtP37GLT9+xm0/foYtf36GbT9+he0/fsYtf36Gbb9+hm3/foZt/36F7b9+hi2/foXtv35FrX9+Ba0/fcXs/35F7P9/xm4/f8awP39HL391Ryh/ZIRZ/tJBS35LwAY/zsBIf9AAibuPgEkij8AJBwAAAAAAAAAAFUA'
'~$b64_ico += 'AAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFUAAAMAAAAAAAAAADoAJw1JAiloRQIq0jsB'
'~$b64_ico += 'I/80ABv/PQMl/W0LS/mvGIL75B+q/f8evv3/G8D9/xm7/fwYtf34GLL99xey/fgWsv35FrL9+RWz/foVs/37FrT9+hWz/foUsv36FLL9+hWx/foUsv36FLT9+ha0/foXtP36F7T9+he2/foZtf36GLT9+he0/foYtv35GLb9+Re1/fgXtP33FrT9+Baz/fsWtv3/F7z9/xvC/f8dvf3iHqj9rRd9/GwMSPo5AiD7MQAY/zwAIv9AAifrQAMkikUHJiEAAAAAAAAAAFUAAAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFVAAADAAAAAAAAAAA4ABwJRAIsVkYCKrk/AST5OgAf/zQAG/9DBCr9bgtM+aUTdfvTFpj88xyx/f8bu/3/Gb39/xe8/f8WuP38E7T9+hSy/fkVsf34FbH99xSw/fcUr/34Fa/99xSw/fgT'
'~$b64_ico += 'sf34FLH9+BSx/fgUsf33FbH99xax/fcVsP34FbD9+RWx/fwVtP3/Frf9/xe7/f8Zv/3/Hb/98hy0/dIZm/2jFnb7awxK+UEEJvsvABf/NgAc/z8BJP9CASbTQAIlekQAIh4AAAAAAAAAAFUAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABPwAABAAAAAAAAAAAAAAAAEMFKTFFASqERAIozz4BJP04AB7/NAAa/zsCIv9UBjb6eQxV+aIRcPvDFY383Reh/fIYsP37GLf9/xi8/f8YvP3/Frz9/xW7/f8Wu/3/Frr9/xa6/f8XvP3/Frr9/xa6/f8YvP3/Gr79/xm9/f8Yu/37G7j98xuv/d8Yov3DFYz8oxJz+3sOVfpSBzX6OgIh/TEAGf82ABz/PgAj/z4BJehCASWiQQMjTlUA'
'~$b64_ico += 'HAkAAAAAAAAAAFUAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVUAAAMAAAABAAAAAAAAAABVACoGSAAoP0YBKYJHAinFQQIl9T0BIv84AB//NAAb/zYBHv8/AiX+UAYz/GMJRfp8C1b6jg5i+54ObfywD3r8uBGB/LsTh/2+E4j9vxWJ/bwVh/24FID8sBN8/KESc/yQD2X7fAxW+mcKRvpSBzT7QAIm/TUBHf8zABn/NgAd/z0AIf9AASX8QgEo2EEBJ5tAAidbPwAfGAAAAAAAAAAAAAAAAD8AAAQAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACPwA/BAAAAAAAAAAAAAAAAP8AAAFIACsjRgIqWkcBKotHAim6QQIn4z0B'
'~$b64_ico += 'I/c9ASH/OgEg/zYAH/80ABz/NAAb/zQAG/83AB7/OAEf/jcBH/43AR/+NwEf/jUAHP8zABv/NAAa/zUAG/82AB7/OgAf/z4AIf8/ASP6PwEl7kMCJ81EAyegQQInbUYEJTZVABwJAAAAAAAAAAAAAAAAfwAAAlUAAAMAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAVUAAAM/AD8EAAAAAAAAAAAAAAAAAAAAAAAAAABGACoSRQApN0cCKFlHBCl6RgMqm0YBKrRGASjMRAEo3kMBJ+1EASj0RQIq9UUCKfNDAifzRQIo7kUBKOFFASfORwIpukYDKKJIASmCRgIoZUcDKURKACkfZgAzBQAA'
'~$b64_ico += 'AAAAAAAAAAAAAAAAAABVAAADVQAAAwAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=='
'~$b64_amblem = ''
'~$b64_amblem += 'iVBORw0KGgoAAAANSUhEUgAAAMAAAADACAYAAABS3GwHAADLzElEQVR42uy9d9xkV3Hm/61z7r0d3jRZ0miUI8oJSYDQSCAwWeBFZIPBLGCDw2JYbNYgtDZrvD8bB8ICSzDBNiDA5CxAJGGEcpZQDiNNflOHe+859fvjnBv6ncHrgG1sM/q03tRvv923q+pUPfXUU8LP//1j/pnNbDYAl3KpA3TlHY7hgmll137Y5ECn5UZgf9RvVGQ/RTcYmFV0LdAVTGJEDKCKelVVBC8wUmVB8fOqPGTEbAPdpmrugeR+C1uUzoMn8IKHLuZZ7ic9z0vZoHCx39vz/Pm/8E9+fgn+X9fnQtnMt8zeDP5onr5Wk8FR4vVkr+VxDv8wYJMRWS/IrGCQ6hJr+J8C'
'~$b64_amblem += 'IoI0P0Hxe7wl1R/S6hPR4CbhUXKE3ao8AHoXyI0icl3i0+vmmL3jB1w8nHwZF9gLgIu5WGHij/38Df75JdjbNbnAhE8vnoiux3L+AaVdPEO9ORvcSQhHA+sNBkVRDcatKIr3qqX36nCoepx4FEGkMnABmfQpUcVHNwFBNDiKVYvFYkTEisEYwYhElxIJf9vhnMJdglyP2MvUy7dX0bvmCj4/mHx9my1c6n/uDD93gNa/C02M9GX1ncP59U6S3Hay88W54J8kcEI7sns8nsKVWrpcCxyFGEQSrKTSkb6ZoWun6JtZOjLDrFnDlEzTNVOkpkOKwYhFxCAieBy55hSaM/bL5AxZcLtZcvMM/DyDcpGhLjPyQxylgqgl0YREE0nFik1AJJwU4fHA/9hg'
'~$b64_amblem += 'vu+Vrxmy793K1+5sp0pwgfxnTpPk5wHgAkMrNdjMhcmW5PtniCufqSJPBD1KsEhMVQoti0LHqpQCmI70ZVW6lrXJPmywB7JvdhAb7L6sNvswywYy0yOTLtanGA+mddUVMPEMkPhRW983BhxQSknuxwzLJYZmN7vMg2wZ38fW/H4eLO9ma/4A824nYz9Qj1NLqh3paEJiRbA+pk4etwTmShH+xnq+fAuX3tVOk/hPmCL9Z3UA2cxm2472R3Dew6zhWR73TEWPsyQIUGjucs1dSSkGzHSySjZmB3FwegwHZUezb3qobGAjU3ZWrQPx4BVKDR+9eLz3BCPUOp9v8qDJt0BVw7sihDpBADUYNYgYrAFrwcZfLQ0M3AI7zRa2uLu4c3wTPx5dwwPju1ly'
'~$b64_amblem += 'i3icT0m1I10MJlVRVD0eXQT7TaP2w5bpr9zCZxebU+FC4CL/cwf4D/l6N1ui4V/ABdm1dvf5qu5XvJZnJ5L2BKHUwo117ArGpicds092MEd2T+ao9GQO6jyMtXYjqRq0hNKDU3BahpTDg4nZPSJINHCNoX3C5it/QFp5f7yDaPPuaMjxkegg8b4ancSQkBlDZsEmMBbH9vI+7nW3cX3+I25e/hFbxvcy1rFmZD6TTC02A0OoObhT4KNW7Qdv4Zu3/GdyBPnPY/gXmKqoPYknrB+a8Ys85S8b7LGCRXE69nkxZmh6Mm0O6h7OCVOP4LjsEeyfHEGXDr6EQqHUAq/BLqwatH0ZfVWYCmIkGmw0fg1GSwvYkWjY9U1bDiKV0cfvU1fOtf9IPDG0hSYZ'
'~$b64_amblem += 'DKmkwSFSGMmQu8qbuWb8A65e+j53D+8g14F26fmMFIykqODxQ0E/Zy1/fkv5ne//Z3AE+c9k+EfzC/s5U7xY4FcNsknEUWhZDP0IQcym7sFy6tQ5nDa9mYPSo0m9JS9g7BzOl7VxIVKhmnUqo0wau1QRWmsENBiptGy7OgGMNL9UG7jUXqI6+WZNvGmt0lUkpF3h+54q6bKSkFgr3QwtbMGd+S38cPBNrlj+JveP7sJgfI++N2JS8KKiitpPJDb505vLSy77j1wj/Ad2gAtsZfgncv6qsRn8utPxq0TMhpjmjEc6NNN21p4w/QjOmn0CD+ueyqz2KTwMXYlTB2rAC+q1ZZSgKgH2pDHQKspXF7bB8KvUpRXmWxE9+lRMfcIDia6wcW1+XBXMaPso'
'~$b64_amblem += 'mHwO0vIKxeOiO1ixdCWhk8BSusT14+/zncWvct3i37GsCzrFlMtMxyiSeEpF9bOi/OFtfPfvWtf1Pwxq9B/RAUyVjBzDBVluHnqpiHlNSnqI4hi45XzEwOyXHCSPWv1EOWv6iRyQHgICufM4XyIqoBKiug8GXt+qB/dNVG/n+KItR9AmHaoRf5X6gQSNcE9AfJoeQqgKVr5REo8HQePpEmuHqrZonULSOhU0dgyqJ+p9+CupSeinFrVwV3EL3xp8hssWL2G+3KZdui4x1qhKongH9qNGefNtfPumlQHm5w7wMxj1H2Z/4XynxRsEfyooueZ5oYXd1DtEzl19Po+afiKrzRqKEgrNEQErpsnV2wavweDVxzRGKwcIBjdxAvjWKVD9voTwXef72ora'
'~$b64_amblem += 'ohgjiGlF7MqI25mRTOb/k8VA46Qi9ZHTnDCTzegmRUPx6lGBftKhm8JD8hCXLn+Or++6mK3F/Uwx6zomNR5sSbkA8pbCb/yz+0K32TSVz88d4N/w34UGLlJAj+PxR5fi/xDh6VaEsR/mS7poNmWHmqetez5nrX0C00wxKCF3Y6wYjJjGan00DR+Nu474gvfBor2Cusr448d4Ijg/kc5HB2jZrDTpkUas3xhB9sh5JqP45MfwNyuHqpyydoAVdYE2PhF9rnqN4fUZI4hVHEpCRt/CdrbxzeGn+cb8Z9he3Kdd6ZZWbKahA32d+OSiH/OtT/57Pw3+AzjA5gQuLRWV480vvNqLvsFg5sY6LAZ+IBuzQ8zj1z6dzbNPZTaZYYTD48LbqDJhJRqAe4iG'
'~$b64_amblem += 'EdKgiOc7BR8coYryVXrkvcSPjSNI++qaFfl+y0ArB6hgT9mLA7SNWeoaoimSgzGDR/Etp22jRvWfVImpWnQgI4FYYQWvivOK956O7TLTgx1mO5/f9WG+NP9RRm6gs7LKiUjmUVT1k06T19wdGmo2ngT6cwf4V4v6ABf54zn/+NIM/sKKOUdEdaFcLDu2Yx+/4Zmcv/75rDKrGBQeJwWJMZFF00JMCAYcDDy+jV7rQtcHUAU8OAeuBF8Gp/DapEasKFYDwjPpZ3WLoGWcYqhToPYJUaNEdQpT4TqhTjAIVixWDBaw0sqsWkVxnYrFYls94OLfNOH1OYXcgfNF+BsGvDgy6dAXw93yYz6z9AEum/86qqXvmp6qaupx24wmr72D733w3+Np8O/SAS7g'
'~$b64_amblem += 'AntxvMjHmCe+UnF/mIidGfvBOFeXPHz12fKc/V/Cod3DWC49hRYkxkYWptbNJh89oMn5Q/SvClxUaoMvc3BjDcYfHUVasbUCeURWGPqKg6b+ectQq/uItJ1HQy0Qc3krCQmWVMBGoy00YPwLuoMlv50Ft4uFcju7dCcjFsl1yMgP8LjQLpMUYzI62mdaZphJVrPKrKNvVtE3s8ywmmlWkSUGo+F1j9WTa07Hdun24Jrh9/jIjrfx4/G1zMqcs2JTpw7F/2Wu+poHuHzHvycn+HfnAJvZnFzKpeVpnH/AyBTvNCJPKXWs836hPLBzuH3eAS/nzNVn4zyMdYw1gWhmpKkqJeL2dT6vIfXRGI29QjmC8RKMhuDGoGU7xFeWXWMvdcEsZoWhmxUGX/3c'
'~$b64_amblem += 'NOlOxQ9VFBWPYElNSsdCGh9jWI7ZVt7DvfmPudvfzAPudh4o72Gnf5BFt4uBLlJqHpthgUdqSTCSkJBgJcWojQiTJSUlIUU0wUpCR6aYNetYZzexT3YAG+xG9jMHsF96EKu7GzBAPoZMYZgM+eL4w3xh518xcPPak54Hn3rcHSi/fjdXfDEWyPqznhL9e3IAgQsFLvIn2qc/XtW914o5YODm84LSPm6f/yLP2fRS5uw0S0WOMYK1kxBjG5yv0ps6nfZQjGG0BONFyJdDuqPanBgVlh+gzTY82RSabQOvTwTTnAgm+o6xsckV/0skpSuGDuAd7NYd3MWN3JRfwU3F33FPfiNb3f0s6m5UHYglpUNGh1Q6WFIsFsHE/yxCJFGTYLD1941mWLGR0yqI'
'~$b64_amblem += 'hvugFlETCmOERLrMmfXsmx3Cps5hHGqPZIPdyEwyw3QHbvF38J5tb+aqwTeZY3WZSJKVlCDmf9zrf/S/4vtmQ8L1cwf456I8HuAk8/Q3KvomRGXB7c4P6B6cvOjAV3Ha6ocz9J6SkOeLMYgoYtspSWvYJDpFniuDXTDYroyXwrFPzdqfbG7FcZaat2OM1HCiVB0IA0YEMdoYfszxTfxtxGMspNKhK8FC5nXEXcU13DD+PteMLuVWdyXb3H3N35KEjvRIJMNig4lqYAKJCKKVOYfv1wYvScsBLDYkUvE+pv46kQyj4b5WExI6WDoIgtMwydCVadamGzmgcwgHZUdyVP9oOgKfXPoAH5t/F4Vb9lNmCo8mpZYXo51X3McPdlZAxc8d4J+R75/O82dz'
'~$b64_amblem += 'M/yAFfnFsR+UI805d91TzPMPeCmz6TQDHZNYi7FVxK+K0AYtMVawWUA7hvOw+yFlaQcUgwANGjNZzNamXTlAC74RQlpV0w9Eawew1XMwLeczHkRJpUM/g8zAvNvNDcMfcNngi/xo/A3uLW/GiwMhmKp0sJIgEW6XWCwYTDR4U0f8JvKHJ2E0zBqsNH5DEj6qqT8Pp0ca7qsGKymWjES7oW7Q6j4dwFBqgZUO+6YH8rDpYzlp9mQeKO7kHdvfyPXjv9NQG5CVlLd4nz37fn54zc+qE/xMO0CV7z+cZx/pxH00NcnJ825nPpPMJc8/4BU8es1jGKvHm5I0M1grjeGhDaXYgkkD0rG0E3bfD0vbQ7QX0WioUrdz6lRHQ8cVXXG5RLHCZIeX+DhJpCsb'
'~$b64_amblem += 'wChqPIkkTNtgPjvdPNcX3+O747/lR6NL2FLeWUOlqXTUSkL1RwNKKbWhB25pNHaNhl4bv8VIcIw61Ylp0ITxa4IRg1EbIn9t+LZ2BCtZ8zlZ+J3oAAlpdJoEUYui9OwUJ3RP46Dpg/ny6K/45OLbEfVll36WM9rlVH7pIa7/ws9iOiQ/68Z/Gs/djLi/Qdhvt9+ZP2zmxORXD/xt9u3ux6Ifk6aGxBpMolgr2KTpT5oUbAb5AHbcr+y8D4YLYFQwqTbdochIiG7TkNfa7M2q4I14fRhKjKdETHNsEm5iPSLQNRnTFoa+5KbiMr45+DiXjb7AA+7OunjIpBvy7lAPhBFIqYgPMdrHPMpoywlihJf6NJDG8MVi1EYnSOqPwZDDfwlZNOa2AyRY6ZDQ'
'~$b64_amblem += 'id9L4n0yDFn9dSisU1K6JCSA4FSZMnOcPHMq29ztvG9wEVv09nKWVZkT7yH59Qf81e/8WesXyM+y8Z9pXvBCj3+P17Iz1lH+2PVPSy7Y9EKspOSMSNMEm4SC0lhIEjCJYDtC0lXGQ9h+Jzx0pzJaDD1Ma5nsDGkwamkVue1/Wg+iT2L7xoQoX+X3YsEkniwzTGUJqYEto7v49vKn+erwb7ipuLwC9jUzXQQjGmkIDRJUzQBHBxBp/h/cFlETv24Vte2USGxTBmsSTwkb0hixiAoJKQkZaRXRtYr6IfInmmGiY4Ro38FqihEb7htrhjQ6isViJcV7x5iSTeZQ5swMn9E/4Up/iZ9mDiMmcVr+/v163Rt/lhCinzUHkAu4wFzMxe6R5kX/XeGPhrro'
'~$b64_amblem += 'hdT/0v6/ajav38xQHZL6kO7EdMPEQjftCNkUjEfw0J2w/U4lXw4FaXUqSF3QSmsqKxLW2hQCGqdoh6sq7w/RXkJubz3dNGUuDZXutcV3+czi/+X7w8+z4HeCQTPpYrB4PBpnCZAY62seRMv4I9YavqoLXI2GLoZW0UuYFqujOGlAh+iSaIalQ0pGEtOgREP0F7EYlRCUpaotJBbInVAH0In375BKPC3iyZGQIgTkyNYFdkZJSYdpDrYHcykf4yv+/2ommbfY1On4bQ/qrb/xs+IEP0sOUMOcj5SX/E9r7BsW3O5iNl1jXrr/b8nDZo9mWULKk2YGmyiShBa+sUraUVwubL9Heeh2GI0gsbET6ycpxZXdN9OHkWVZ8/i11dFtGJqBuBaMP0kCYbiX'
'~$b64_amblem += 'dJhNYbcs8p3Bp/ji8vu4Nv8eisfahEw6ePV7OUeoJsYaFFWl5YjVQKQwcSpg1KoVI5ZEU1J6JHTo0CPVrDZEQ6LN6WFbJXJEeSQLp4B26OgMHTNNSo9MQ1Qn1g9eHQU5PvYXwuOH37WaVv3oui5IJA0nj3hQYYPszw3m23xa34pnXGb0slKK9211t7yUydme/9QOUMHp/ix5ydsTm71yt9uVH9Q7wr70gN+UDd11DCQnS00deU0CtgOdacGXyva7YNvtMFzUyG1pNbloiG0TUCgrqMMxNxJk8riQwNa0ophEMZlnttdhrgNb84f40tKH+Ozg/dzrbgYLHXoIZkLipI0eNWOR0ciD0auseEsEE2v5yoxtjL6xMBUbm3qKw+Eo1VPgpMRTEqRYHC6c'
'~$b64_amblem += 'OtoaqZTqlYdUyQYnkim6OsWUrmaODaxlE+vlAGZ1PVOspSPTlBqUK0pynLpwosSUKjieif0OQyKWUgtWyz48KLfxUS5iUXeUPelnpbiPbnYnviBqFf2bnQQ/Aw6gciFvkjfxJj1HXvEBI8mLdujW/PipM5KXbPo1elmP0uQkWRKivtWAofcE24P5B5UHbxSGu8HYkOqoD2+tRhOs8fyW8kJNTa6GU2q6skx6pYQ0C6MkqWOm12F1D7b5LXx6+f18evHdbPP3YoyhK30NhFHXGoCXiYtcu5jU0ljxqUjLJ2ViKqy6d2D8CKF2iC00rWh70nrO0txvwtXrfoZUKJNG0lEYlPd4cXh1NAxnQ5c+s7qO9RzMvnoEm/Rh7MuRzLEOj2HEiELzMHAT3bQC'
'~$b64_amblem += 'WQ0GL54ZXcNu86D8FW9kG3cVUzKXOfK/2epue56i/2bp0L+1A9Q5/2PtK99rSH5lh9sxOn1uc/a8fV+MWkGTkiwzmCxEdZtB2gtozpZbYP4hDYdwQs3Nr16Ub0GaIpG41kr1hTbo3yQZlUMYAWsUYx3T3Q6rp+BBeYDPLr2bzy29j+16P4lN6UgPj8Or1z2ifbvIrZ1OsNZijEVVo8s1TQbvgpKENDNg9ckkNQW/GoAJllz1CCbTNkVD1YHigstIaxqtNSjQPqmkamHHvNHjcRQ4zWunmGU9mziaI/QMDtPT2MDBiGYMWaYgx2LIyEKNIILiyHRahrLIxfL7erdcU/SZ6RTk79vh7njpvxU6JD8Lxv8Y+Y13pyZ92Q6/Y3z2qscnF2x4roxtCSmk'
'~$b64_amblem += 'aUBuTDR8p7DtDth5V5hTMkkksalOvKj6Sk4MjWvrezLBxdFoaBrfCSuA8Uz1EvadMezSrXx08e18dvg+dukDmtqOZNLRMFDi272ziTqjMbUm/1eU8Xiwt+uvAFY6dLJOOBlUJg2zctPJ3oRW+JERU3eDpYJJQTR6SkiVckopcJSNGkWdgLU4HjX1o/qrpnYuR0nBCMST+Sn216M5js0cq+eygcNQYKxLOFzoN8d0KKUHkvMh83vcwVXlDKsz78s/36a3/xaQAOV/BgeodXkeK6/600S6v7Xb784fs/apydPWPY2hKTApJKnFWCXpBuNf2Ar336oUy0Jig6VVQx3tY15aB39LRKQ58usatK3QGS+HCiKebkfYZzrFpQM+N3o/f7P0xzzk7iazHU2l'
'~$b64_amblem += 'i9eY5kx60U+4qs00iiDk+YjnPu+5cujhh+HKMJvgvEMVOlmHT37iU9x0001kabc1lrYSIZpIfCr4NLwiNSChJRZcwsYGmcVqKG4FgxNHzpAxA8Ys4yhifA89hnAl/R4xWWmX5kEhr2CEp6AncxzuHy6n+KdwrJ6tXWYYskzJGMHgKUnJQOCvzIXcweXlNKsyr8Ubt/o7fv9f2wn+TRxgMxcml3JReZ785v9M6Lxht+4eP3bVU9Mnb3gKI1MgmYRC10I2JZSFsv0O2LUlXH5rI2bfAlV8hCtFtHGAKMvg1dejiapRt4cwK1tjKwj4YPzrpjtk0/Ct8Uf568W3cIe/htSmZNLHq6v+Un0Fm+GXdlKljSzECp2H0hXccMN1HHHEEXu9Pq/41V/j3e/6'
'~$b64_amblem += 'P8z0V+Oca89VNmkaImgbIaIFi1aQqSASHCBQKGK7TANunxBoDkEWpmSsY4ayyFDmyWWEosEZ1FIlQ5OOoHWFUnWkPSVjBqgq++ihnKpP4XR/Pms5kCGL5IxCaqkdURE+at6gt8sPXU9nUqf+V3f4O971r+kEyb+Z8ZvX/maiyRsWdCF/3OqnJ09c90QGmmOtCaBLAkkflnaqbr0V8pFikzidtUInRCsIZQXYWKmg1T+vsP0G1a/jgPOe1b0u+8zB1f57vG/X73NF8RWstUwlcwSR27IubNslbRtdaufrjTZKc+IAJDZlYWEB5xzj8ZgkCW+DK0uyTofxaLRnnGqrZ1VpT/v40ra4kNSMvhrZag8mRGMuNUdwEQnKmJZVrNINoDBkkQXZwaLsYMwg'
'~$b64_amblem += 'NBE1iRG/YkjVrxKPr5Olrs4gCDvMfXyRP+O75m84w/8iZ+mzWcsBDFigkLFm9HmufyPvNa82D3Bz2ZPpd66zh9y33d35+X9h2kQNPZt/C+P/BX73WR3t/NmSDorHrHqSfdK6J8qAHJMEuDHNwv0fvAXuv1Ypx8H4w7hhu7xTyrrIC7m4jwbv8CFNER8jl0fb8oRa8fgVq3DobJdk1Vb+v8Gv85s7zuMK/xWm01XakSl1uGr0XScH02NaM1nhTg6hy54nrqpijMFaK0mSSJYkJEmCTZJYHJsmc9rjdJE9oNWVg/Mrj3dt/cfKwEBAlLw4CsbkMqCUnD4zHOCP4mHuURzuT2fO7xurh1FVD4gJQw+161XppUpAk1Lt0mcNuQz4mn0Xf2KfzZflHQjK'
'~$b64_amblem += 'DGsYsoAqPFcvktVsZMRAVfnQWo48Ohq//ZfOev7VHOACPm4v5aLyqVx4Zke6fznSvDxr5nHyxNVPkmUtMInBJIa0JwyW4O5rYfcWRWywOO9XHr4xtYnw3YRbaJj79RJhQNFWNaB1jHTeMWe6bJzK+Dof5qU7HsHfDt5OmqRMyZyWWsYG0GS9oBElmVT5b0uPtHL1FWNg9UBjhf2I4FRDkaoq7ZNCVxT2K2nde31LdU/jZ+IvN8GjQoVWfAevnoIxY1kCKVnHvhyjj+IE9zg26rGIJFWKJAbbPuJWANyKp0QwTMsachnyefNW3mqezeXyGXo6i8fR81M8Wy+0fVY7J8VqNaOL5zhoVcQyftppuv6rO8CFXGgu5lnu2fzhwal0PjHSvHfq1CP1KWuf'
'~$b64_amblem += 'bAZSIFYwXcH2YecW5YGb0XKEJhZtKzNMRj4fDSKw1rxW0d9H7D9+XuHbMdKB4jTINB/Sn6Kc+jFvLH+RPxi8kJ3cz5RdFesJ11YUaRAdaWH4KzUMqUdwpZXzVPCSaJtfpCujuIqI/IT3q9IykUrUIagqtvVDpRr21BU5erNYY9JDtCXS6+vz1FGi4uqnXVIwZIEBu+hJh6P14ZzunsYR/jRSeiHfx1MpaLfaDhMdjVJLDIYpWct2uZ8Pm9fxQfMaFmQ7CSn7+SN4lv5u4igLheOMcR9p2ei/WK36r+AAIapdwJ/0nJiPj7Xc/8juicWT1p5vR1IiiZD0DF7gwR8rO+6tpMHDbG5V61ZNnybaV0VZdYy70MQR30T+KgrVBqcU6pg2PQ7s9PiC/F9e'
'~$b64_amblem += 'NnoU3/d/y7RdRSIdnJZ7rq2oGJp7i74TOYdp3nL5e960ia6UThbTE3doTSeI/KQHaElJ6MQJOYGCaXU6NtHea5MCaRUkqE7PMlxLXNVVJmfAEtsQPIfoyTzSXcBR7tFY7ZAziE/FTFyUCc0kCCiQdJhiNTfYb/B2+yKulq+QiNEj9Ux9LC+2A+ZzI8mTVyWb3vAvkAr966ZAm3mTvYiLvJfynaX6h29INuVPWXO+LY1DjZJ0hPFA2XKjZ3lH6PJOQJfSvDU+GrOvI1a7exlPAHXhNqG2H97gwpdsTFfhsvt5Y/4M/jR/GbksMSWrKCMmXmUftWpDe4p94vJJ6+fUMKiRphFQI+jNOphG/bn9SFo3tSaMRiusZ3JrUjiBJlSvGifQVq1bj+vXXYAK'
'~$b64_amblem += 'DKin/sP1C0PtE2mQNucmZaBZhLoKz5hlFthKwZCD9QTOcs/lKH8WIpZcRhVBTtrakBPidCgqjinmKKXgr+2FfMy8iUUe5LH+hZwsT7ADFgqr9sI5u+GxERGyP23j/xd3gKrofZ5562ssyS9Py6r8/LUXJFmWoVbJpg2DReXBHyvlKFCMJ/RtpIlw2hoaV2kK37plLxppzZUR+/qE8BHpOLizlqvNZ/nN8my+bz7NtFmNIcGL02hUcQSgkXbQFZygmjaxUnRHG6nntvlPyj1PcJAaobaKmCA/KaeXFdG+5XisaPJVX0ndAAxXpPa+KkH0NTNV46mJxNNAqp+GkyBc8/B5KQWllCienAGL8hAlI45yZ7LZPZ9N/hhyHVFShIGcGnVr8OLqaXs8lpRp'
'~$b64_amblem += 'meMH5lO8y/4693M7z/SvkQ1sMmOWMXQ+Msumw+NJYP7dpEBV0fs83nEuav7IkJRPXPUMu6o7TWELsp4wvw223R2DlIkKy/jW4LrutXTzUaSnQTY81W+37x8O3JK+6ct+yQwf1N/jQv+LLJqtTJs1sRPKRJphRFbUctLi9NR6/6KtZV8iMtlUk0mCXTvy70m73gOZo2JUROKctNEraZ060pKY1rr60AnUp0pvQgrZID/E2eRwf+rayauLJ0JMKYmna9X91VxLLbWkoCTH4ygZstPchyqc4p7Eo93zmWUfRrIcjcyyR2ESOSkaH2GaNWzhNt5lX8pdciNP878rIA5hX2P0g2GkEvln1gP6r+IAsej1L+CdG6zIB0tFNvefyP4z+8jI5tjEsO0+ZecD'
'~$b64_amblem += 'fhLeUG2tCppEbrSKVjHS+laE1yp3rfPbcCoUWrKGNRgzr/+Tp/Fx3syUzJDSwWkR60ZtL26ZFO6Z6OS2khJaYlMr7ymCNYYkSUiSFCOC955JWrOuqH9r9mds6vkJY1dRERFJEhse05papULbYp/1ibIS2dkzvWmunTYQcSu1dOLxcemHl5AClZR4SnHkUpLjyHGMcVICnhGL7JIHmWUt57oXcoJ7PKpQ6hirtpWptVLA+PSdlnSZYsQy7zW/wQI7eIq+2g5YGFuxj1xlbvudn9IpMEG6+5dwALmRYyVIfSTvN5oecEr2qOLImSPMIC0wiWX7/cri7qiqUIvQtgSmJqJZg+5UMoB+Isb5duurfqyCkn1lH+7nR7zGP5ofyReZljV1vwCZlC9fiTLJ'
'~$b64_amblem += 'xBqXVhLRRl5iG9RYI0mSiLVWyrJkcWmJhcWdLC7uZjAcNYP5rbZZBXm2mgMTYrftUtZ7z/Jwgfml3exe3M3S0hJFkSNGSJKkdoh2MayywjmkSrV8bQFetL4RP1Y9AR87LK5VBHt1lXsEclwsmB1FmBmQEpWCRbazwHaO1Edwrnsxa3QTQwZxpNPstd4P754joYMAH7f/gw4zHOsfnSyxoxSRN8wkG878aRfFyb9A3m8v5lnlr5j3vlo0ffK+dmN+Sv+0JO+UgLD9vjCja0yYgG1oA003lwkuT2PusgLhkBVnRfXmO/VsMvtymXySv+AllGbEFGsoKSZ3c7X7VkJrZqBJeiapQs0XxgZRXeccg+UhXseAZd26tZx02Akcf8LxnHjCiTzsYUdjjOGZ'
'~$b64_amblem += 'z7yAxYUl0iyrU6aV2Y/GZkctKWosy4PdPPtZz+YVr3g5111/AzfeeAvXXHUVt9xyMzt2bQeERPr0ez2sTUKwcJ5I/59csFGT/rSG2FUVI6a1zKPZX1BdcT/x8t0KPlVIRm0MUkkMSAXCDu6mr6t4tP8lbjWXcaNcGocn07q/shJxC4+RUUrBJ8ybeLx7kWyRW3VRdmZW03fDQWfA3QXs5Sj9t3aAC7nQXMRF5Uv50CG5ji/qSs+d3nmU1W54ubvuhSL3QQxWJylrNUuz+qrK/yOk2bxtvoVvaGRiany88NP92JfP8VY+IK+jY7p06OMr41/B96/fb4U9cHhZMQsMWGvxqgwGA7wf08n6nHDicZz96EfzmMeey0knncj+++9f0xsAtm3bRlwIH5XS'
'~$b64_amblem += 'pRqDFF2RPlW8JgiKEKqeffbdl83nbGbzOZsDpl4U3HvffVx33fV859vf59uXfpfrrr2OhXwnCT2men1savAupDZSD8JUtHtDtUrViEzmBLVOY0N48NIm3mlDyY4nsmmlTgok8eRGMwYyT8GQo/2ZrOMAfmQ/z1B206Ef0DqJa55aFu1xJJqSM+S75pMcK480V/K1XIQTZuzo9xYdv/fTokokP+3U5+N83H5Vhu/PmJ1+ZO/sYnZmyo6Skt1boMg1rAXVvSgf7yXnr9AfafHYq+GNCeeP/QGDZZOs54PyOv7W/G+mZK5xGpE9O6Qie8HgW1lJO6+3lqIoWR7sAizHHXcs55//NJ7ylCdx0kkn0e1261+uOD7Oe7qdDsPRiCQJM7itIZaf1MRd8SyC'
'~$b64_amblem += 'uq73ntFwJMYaEpvoIYccwiGHHMLTnvZU8nzMVVddyxe/8CU++9kvcP01N1CSM5XN0UmzQKirg0owZBMf22tclSe+PhQrbaGgoh3bjkI941YVztTzaPE74uPfcFjcxGm9mwdYpRs4z72UK+3nuY8b6DIdRVZlL/QNT4c+C7KdH8s1rNED7DbuKRLs66ZZ/6Ultn3vp+EEPzUHuICPm4t5llttPvJ7qe+dc3Dn6GLT9L52ZEvmt0KRU0ebNkN45SDQhBNo3IIeteybC9/kuBIjhiVhvazhXfIqvmzfwRSr6/SpphY0HE32IDFXxLUGfI0qEpZxnrM8mGdudg1Pf/rzeMEvPZ9zz9lMr98PxuE843Eei9awxz1JEsT5gO1CICXHz0Mxv2cVXA9iRg+p'
'~$b64_amblem += 'yo4WdwhrLSIiznn13qPeY5OEM854uJxxxsN5/f94nX7729/hQx/8CF/54tfZtush+naGbreHL33TEKuGpRG8NDsDTKVEV5EE0agvVMlM+zDlpT6cBC0UqSqibeuUTupTI2NRttHTVZzlnsfV8lVukm/TlX4UH/B7YGJePBl9duoW+syKJUXFJ8byxzgetScH5d/IAS7g4/ZinuV+i0+eMvb5G1fbtcXxU8eaEY7d24Lxi0wWmV4n2frVxdUWZaFdBchKeC8ajcNhSZllhrfLi/lW8mGmdA2esmpUtRRsW9cqittqazCmQSsFaw15XrA8mGfD+v147vNeyite8XKOPvroaPRO8vE4boMM2kRUszk/AXxQNA6sNI7WyEP/BFgJR1GM6wcxNgiLqnOh'
'~$b64_amblem += 'trZGVVWKPEcV0jSVxz3uPH3c487jjjvu5H3v+0s++P4Pc/+D9zNlZ+h0Mlzpa83TujEmpo7nPub5Fc3ZVyd0ZfQoIl5RE+smQbErSHch9XKxuChVsXQZySIFY47T85jSNVxtv4SNYl61sC/tGTklkYSRLmGComouYs6cNuteuuS3v+efewr8NFAgCfn/N5NS/Dt6MpueOHUqxhiZ36WUeZQJhFrbrGq2NA2mVu4v7VFdnUD2Jzu7AZe2JMzS58/NL/Et+2GmWYuXssXIaZlk1SSrm7eyEorBJgFgWFzcRb/f4XX//Xe4/PIf8Gd/9qccffTRkue55HmOV8UmCWJs5VDaCGppsxw75uFlmeO9Wzk2MMkJkr0hUFC6Audc7HQT9zW1TjERNdaqsQb1'
'~$b64_amblem += 'Sp7nko9zOfTQQ3jzmy/ih1d8l4vedCGza2fYOdgRlmIk0uoRBLynYs5W1JImr28CU+t3xEsZBvAlDOK71n9Vn6CUnJIi3Ic89g5ydsu9HMJJnOWeg2DryTFpQRpNyaYxLasrc2fEvHkV+x4Ua3Tzb+YAVeqzw+z8tUSnzjy0e1SxNpuzu5bL2vgbWI96qVt7eqripewxPb4SulVtPVbo7s6xineYl/LD5BNMs7aeatqTF6yyFxZNI2uOEWsTFhcXKMuCl/7Ky/jBZd+Xt/zRH8qBBx0o4/FYXFmqsVaD5Dra1piuCG5l6XDOY8TS7WRYa1i/fl1wfO+QKhdv7wGb6By3HCDep9vtYa2l1wsf1Sulc+qiI8hEza51H8KVJXmes3HjRnnjha/nB5d/'
'~$b64_amblem += 'm1f92q9R+oKF4SI2se3x+BXs0BZVoiGjQE2I8DQ95KZr7GraRHCA0CsoohOMcZJTMsZryW65j9VsZLP7JTJ6FOQNqW6CStbeMRVWF4iYdaUt/4A9tGb+cf/+WXjqhVxo3skr9XWceXCh+cdX2fXJif0TZH5UymgUhGmbWVutmzSt6Nxc7PYpsKJp06bXNiQ4YRVreK95Gd9N/ioYvxR7RlMmeDVN86XVqk2slTzPGY4W2Hz2OXzow3/JK1/5a6xdt1bycY5Xj7Wm1g5q0yJcXCskIqRpGhtgluFwwK233sp3vvMd/vojf80PLvs7UI+IwXvHS1/6Uvbbbz/xzoc+QczOrLV86lOf4tprr6WbdlBVXOEY52N27dpFlmXMza0mTS3WWjHWUDgn3nkR'
'~$b64_amblem += 'IyIT62nCt7zzFGUha9eu4UlPfgKPOe8cbr3lFm66/UYy0yGxyWRNIuylGdhyUWm21E8wYffAtdp0Qk8DsmqtMzRmQJ9VskmPki1yB4UMsSQTuzJlz2zSIOqBEzLtXJIzujvasv6r1gA3cqyA+GUu/t89WTV7/Mxx+bAkWRooSXtLejvn9q20dy9pzeS4R2tNo2gLnlPWsYH3yq/zLftBplmHo6iygb3Tn3SFxm3IccVay+LSbtav34c3vemPecUrXo4xhvF4LNbakBK18/P4OpwLKFWWpvWfuummm7j00kv59re/zTVXXsX99z3A/PICAL2shzU2IjBmcodRzdac3Imk6ukkGddedTWv+tHfYYD16/fhyKOO5OEPfzjnPuZcPeOMM1i/fn3I5L2n'
'~$b64_amblem += 'KAqMNWoaBl3wL2spi0K8V858xOn69W9+iT//s7fzBxf9EYtLy8xNzVIWZQQfVoyK1riMabjdmLpW86qgoS+iOrkETdUgWkZNipCvJHhMDZl2WWKnTutqzvbP5TvmbxjKAqlmqLi9kmrjW+CNmMQbexGe8/6phbD8M1IfezHPcq/mc08rKD9zdO+44tDscLtlocAqEySo9lC614qHrjXGz4pcf5LH3u72gqNkLRv5hLmITyZvYoq1eIqqomvLJdTwQGuZSwWxiDEWr57hcIEnPekpvO1tf8Ghhx5CWZbivcda26QhEbev5EpsYuuf//j2H/O5z36Oz3z6M1x5xZUsLi/GyGLodHqk1bijK2tWZOkc3/vB9zjp5JOlKIp6Asw7R5plvOhFL9IPfehD'
'~$b64_amblem += 'rJ6a1dK5GgHy3pMXhYzycd1I2rRxE+c+5hz5L8+8gPPOeyxTU1MKMM5zjEh4bJ20o7J0WGs0SRKuufo6fvXlv8FlP7yMNf21eBcU3erdAxEWrQR4qeeKpZZkrAfxK7VqtWF3GYYOKd5npFGtwtayihlWM4RO2F6DMKVzFBR8z3yMXJZJyeoMYKVoWKzSvSppiXvKwG3/J6lP/1NrADmGG/Td/CjNGb15TbKeQ5JDZcdSgak4vBMm2GKnr8gx27uw2gxFrz605lvHbknOGvbhK/I2PmnfxBQR7amZx7qHuJLswUkXSZKE0XiIK3Pe8pY/4gtf+ByHHnoI+ThHQK0xk3VLzO2NNWSdMK/5uc9/nmc+8wJOO+U0Xv3qV3Ppty+lLApmp2aYm5ql3+9j'
'~$b64_amblem += 'TMDv1fuwyC4u6KsOoP9XVDJisBGd8S4gM4lNdKY/zarpOWZ6Mzy05SE+/JGP6NOffj6nP/wM3vKHb+GOO+6kk2WkaRocWv0E5Jok4SQaj8eceNLxXPKtL/KrL38ZOwfbUA2NSp1g0zaZfl0019l/a/qunskocVpS4CjtiNlswMCXOC0irSLWCDLGy5hSh5Q6Zp7tiApn+mfQYRoXd5tVZw576RqGWWW5qJUCyb+4A1zAx81FXORv4L4XdMzccUekRxeLI2MKB0b2JN/JXm71wvSY2QQmIs1WxolpijBRtJp9uJIv8iH72/SZQ2OzpS2KtrfyuX3l0jRhcWkXBx14AF/+ypd43ev+O2UoFsUmtpFeqGalvFdjjGZZymA44AMf+ABnPeosnvbUp/LJ'
'~$b64_amblem += 'T36C4fKImf4MM/1ptcaqd8Hg46LFmPKEjquVSnFzcvOj1ClQhRGH37Ui2PC70sTaUHG70qmqaqfTYaY/w1R3Wm+66Sb93df/Lg8/9TRe+cpXctuPf0yn0yFNU5xz9RSbqiLGkKYp4zwnyzLe+a6/4F3/5x0UUjDKx6FAnhg/8itIdj4q4FXokavRJI/DRdRnwRUUZpETVu9kpBK5QyVFLJILHeIZ4RijeIZmnq7OcKY7H1Eb+w3yk/IVo2huxJw6bda+9J+CCP0THEDlGG7Qt/CjuZz8wn2T/bXn18pCkce0p4U6tk/emPZIa7ipxmV0Usdn5VSTo2SKOR7iNt5j/yupZOw5HK57OJ22CjoRIUksC4s7Oe+8X+A73/025557DuPxWEKKbJthEwSv'
'~$b64_amblem += 'odGUZRnOO97//vdzxuln8JKXvIQf/N0PmOpOMd2f0TRN1HsfpTelxvmDtk6I+HFxTEgSRCYbgnuB/w0aliAJmNZ6jPr327xSVfWlA/X0e31m+rMsLS3zzne+kzMefga//du/rQ888ABZluHVB0cQQb0X770kxoh6T5EXvPwV/5XPfO4TzKzpszhcwCY2dtG1ER6YwIVWnArtaTICPGrFcc8oZWwHXHD4vcz7sHXSM2pQIinwFHjJURwLspUuU5zkHxcGlerjcjKMNrN3okbM/1jL2hn+kXPE/2gHuJBv2Yu4yN/DHb+6WjYcdIA5tJgvSiPtcrZl4PXyuIkdolrDgZPdX5o1pnUnMjS6Cgb8uXk+S2YHCaFA0qojtmJF+oQCiGqInQKLS7t45a/9'
'~$b64_amblem += 'Ol/84udl48b9JB/nkiTJHohHWTrSNCVNUz772c/yyEc8kl/5lV/hphtvYro/w3RvBlVVdb7l6KZ+S0xcn9SK4hojuSZxJxh1t5eVHCWViE5YETESVOri44iNQE/lHFYMxliVuO3euZLEJsz0Z1leWuatb30rDz/t4fqOd75TE5NolmXqnGtnhYgxYq2R0Wgk5z3uMXztki9w4MGbmB/Ok0Qn0Ar+nIj2zXyGr04D2rMEgevfS3K+vb3HdjfgDafeLEtaMNYSJI9U6wInOV5zSkZ4SnaznTW6P8f4syjJY43BhBtEdQKjkBuxB4yNPDu+JPsv4gCB7HaOez2X7gfJfzswOdBTdq2POe5PmjyYLG9XbDJH67y4MSHfnhxihln+Un6Le+zV9Jmr9Xkk'
'~$b64_amblem += 'CqKpTKZLTUshUAhUHcuDBd785j/k7e/4CzECRR7mEiqUSURUVUPU72R66623csEzL+D888/nRz/6EVO9afq9qdDg8r41BGNqxc6YqrRSHonr7BArSAKSiJBZs4INKhOyIqkYMoLhJ4IkhPSpOgVsa2FSrQcnUdk/vg/OOaxNmO7NsPXBbbzqla/kvMedx4033hhOgzhwHZ+HKmiapoxHYzn+hOPl69/8Msce9zB2DXdiExNrs2o4hhoBquoBFx2kUSP1NYU615LZdMQH7pxl2Q31Lzdfi5MhA6eI5DgN9YGTHKWIXFLPkuzgQD2Og/zxjGU4IRPZplEbDZwMI+ZVQPqPKYT/UQ4QYU9dYMfv7mP337COTW5QFmJ/wpSTb/W8vLZnAKuTIZwIlVye'
'~$b64_amblem += 'BUqKmo7lKFjDvnxB3sZlyV8zLQHrb4stTLA6V9IOjMF5x3g84t3veg+vf/3vBMoAYGw7SIiWZUmSJKRpqn/61rdyxhln8IlPfoJ+d4qp3nQsZisltKCzFgXMQ0yW+kNQPmulLjZG/UQgQcmMIbG2AT+9x/sAbgOkNij0J0Aize9baVKoKr2SljxLTL809IpEBdS5kMZN92a45BuX8MhHPor3vPs9ZFlGEpEljf08VSVJE/JxzkEHHyhf+PKnOe64Y9k9mCdJkmD0RuuUqBEg8GHuOOoB+VZnuZotKNWzNhnzmqtXgxnzt0+9gdXdIfNOMKYIBXRUpfBS4MlRKViWnXKEnirrdBOl5A0sKxNvvEG1FMyJ03b9U6OVJT9VB6imvF7LVzcaY160r93k'
'~$b64_amblem += 'hy41bQa97IXd6GnNu+oK7F/BaUFHZ1lmN1eZrwEZooLDM8UabuASLra/R68V+ffka+7lhYnFOUdZFnz4wx/iZS9/qeR5XqdDLQ5qbSR33nknT3jCE3n1b/82y0tDpvszFa0hAoPVzHkY6jBSnQGT0bn6npU6ipNIWHqdAOpdcwoaq6X3YYeHjXAo1UkQwlnb8G0436VKsapbrWpNe+O81BBw6RxTvWkGSwNe/oqX88JfeqEuD4eapqk652qo14po0kl0PB6z//4b+cKXPs3DHnZU7BybOBQTU51afr0itzRTZb5dE1SDNeroGcdLLtuX9f0xH3valXL82nnmXYI1JaUWlBrqAi85XgscI3IZ6XH+bHo608wRNBBdnewaEYzKbzRQwk+xD1Dh/r/G'
'~$b64_amblem += 'J//gwPSI/3GoHJsv5GWSiJl4IGFySLs95FLH5kh8cxRMs4p7uIaPy0VcoP+LdRxAwYCULgbHhfbRPGRuDZz+Sq9mL8Y/0dyN7MK8yPnwhz/Ec5/7bMnHeezmNiT/Sls/SRI++clP8apXvZIHH3yQ6f5sQyGuTSsY4aQIooiJEb9yfgNaG2xYHYaIkkRnMEDpPQcefjizc3Ooc5RlibGGNElwwN2338HSzl31104lZt2C16CQ7VTVaws9axEMa1aVThLMq2LSGMPyaInTTjuNj370oxx22GGSj8eB29RKJsuypNPpcOutt3Hu5sezY+sO+tkUzrlmed8Eec2smIuWeuNlxUaxBuYLyxP3HfOJJz7AwjDlv116BF/dsg/7WsAnWGkW+NmoX9pjjgW2'
'~$b64_amblem += 'caX5GilpQ4+f5NTGd9Y/Yd5t/fo/pC/wDyoWFJVncZz+Fp/cTyT7wOHJsR1fdkUDkXYS3myN/e0JRGpr5MEzxxxX8WX+N0/iPH6dE/TxjGQeUGZZxUfkt7nGfpEec4HgtpIiouyRAlXRfTQe8v73v58XvOB55OOx2HaxK6FrmqYpxhje+MY38qpXvZLB8oip/hSlcy3V5RaiZUwLo69SEcKaaomayxXUGfP3Jn0J3XFr0Exg+5YHePCeu9m55X5ZemgL8w8+wPZ77+Whe+5ByoJ+loaNlNrO9ZkUn1t57jbz1e1tGQ23Mn7iVelmXe665y4+9alP8YhHPFIOPvhgiqJorS0LVPA8L9hnnw2ceeYZfOzjF+NKh41NxIknxJ5jpayU44qbaHuJ59r5'
'~$b64_amblem += 'lH0sPHLDMuftt417BsJVu1YxYyMzi8nAWjJmVtchYtgu95GQTjx+ZKk4EZOq+jVjXf6bfwhV+h9YLZ+TXMoH/Uk887c32cOeuNYfXIx9Yc2KrSqy1/dDasKVVqpsYpiTKS6Rd/M28zw5wzxTXsAfsIutCMIqNnAZn+Cj9neYklU1tbmZS9/La6oKaWMYDBf4i794Gy972UtrSkN4LqH4rIx/cXGRF7zgBbzrXe+i1+mHiOv9hPi4xHxbZIUGc4zwImiF+lQ4f1IjN0gqkBg0MSJJrANSA71uh6luh34no99J6HcySTsd7WUZHWuiImS1h7jaAVAfRy0URyajz8Qh1T6rJqd+vPd0Oz3ZuXMnF198MaeeeipHHnWkFHlOIPtJxTSVPC849NCDOfLI'
'~$b64_amblem += 'I/mbj3400D9kD2W7FVqougf9sD24mhrPpVuFJ6wfsmlaefLBu1jMlcu2rWPGNDPe1Z8xIjgp2Y+D2C3bGLCAjWl+izMUlRU4ONXOp3KG21pjcP9UB1C5lIP1dZw150Tfe4gcM4PvgnixmNawSRuZl70iQV4diWR0sHxQ/hsXyxukz3p+0/4VXb8ar47MpCyzjb8wz6c0Q0RMdaJEXp3uyZCKiW6SJCwP5vnd3/09Xv/615HnAeZst9Gdc2RZxpYHH+QpT32qfvWrX2WqNxNmQ2rOgDQt/paWTaXSEFKegLfUOL80uXor7xcb05+mDlBSUTqipCgZnlQCm96qJxGNOX4DpbbPucmY12qCN1KNMomxCUZkD2JU3IApWdZhOBzy8Ys/zoknnsgxxx5D'
'~$b64_amblem += 'URRijZXWGKiURSHHn3Ac6jxf+cYX6HdmApLUNvJKoqWFU2q7m19N9AlY49lRKPeOhWcfmjMeC489ZDcGz7e2rKNr/MRpK3HLjyCsYT+2yJ2tQ21Cu7U0YruiLI1ZrtIg/092gAs5J7mUQ/wJPOPFG82hz1vHAWWhhbVi9iAq7dGHliYd8uroSZ9ClnibPJvvyYcB5Dz/azzCP5uBDjGSMmf6vJ/f4Gb7Lboyg1dXC1FJO9RLSyOHYPxLy7t5znOez//5P2+XIi8kMSYWd8FRSxdy2jvvvJMnP/nJeuUVVzDdn8GHIlCJ8pxt4drqNVb5v6nCYsTmTd2wCh8TiScAYY+wNbGYNZCJkhmVTJSegZ5A10Am4daNH60EbGyF/K7syZKfyPuahEfaLMy9'
'~$b64_amblem += 'vTkNDBDmGlIpi5JPfPITnHHGGRx55JGSF3ndsDPGIMZQlqU89nGP4YeXXcV1N19Pv9OPki97uObK9KSRq6eRq+xbuGY+4ZjpkhM3OEYjw6MO2EVCwTe3rKEXA4rEXc4ATgqmdRVg2Cr3kUiyl0JWLbBxrLPvhaXx31fryj/kBLiAi80G0r87zj7ylCm/oSx0HB1gch3R3gTNgi5MSZ8eO8zdvE2ex+3yA7rMkvk+F+l3mGEjpRbM2hmukS/zFp5MT6bjwHuthd+e5mq+qiL/8iInn3IK3/rWN+j3u+K91kZrE0tRFKRpqrfddhtPetKT+PGPf8xMf7bO9yuuabPErllEVAl5SAtxMTFZjoWt1lCnqZpYxFQoRPwsRv/MICmqmSgdo5KgcWIoMHy9'
'~$b64_amblem += 'KrkXchVGXhgrlF7I1ZAjFAqFh1KhVNVSg0ywV+opXM8emqo1G6gtsqWtRqQxRopiTH+qz5e//GU58xFnkuc5VfqocfQzTVLue+B+PesR5/LQgw+R2ZT6IJhc4FHzsJqIRXuQB4My9HBEv+R7T56nj6MsodNT3nvDRv74qoex1pi4zT4NG24ikS7RDleaSxnIAlZtPe4a/4BXSB3lkxfd9i/y9yzcMP8v5AdEV+PPXm3Wn9LROZfr2Jo4Obq3tX4T3/OhkzsrPe6T6/kDHsed8kNm2YchCzzB/Cb7yaFhEEIsy36Bj/J6EpM0Obe0Z8aafLjKO40x5MWYVatX89d/9RFmZqbxriJ0hTtWxn/ffffWxj/dn6F0ZVsLNHCppdmWFVdACHEZ/IpSU60E'
'~$b64_amblem += 'eoMVCcviRaXC6xMDiVEy0QhnKl2j9MQzZTw946UvjtWpZ3q8THd5kTUyYnXimRJPV8J9u6L16ZFWj9UgSmKlkuRtOSe01utJfS2l1bWmpW4tgPdO07TD4uIiz7zgAr3jjjs0y7Iwdxyn3Iw15GXOpk37y1v/9I8Ylctxc7g2cx4rGp+0+UMTwmUBTJ2ynuuWEt51cwebhZ/mI+GlJz7Aa0+5mZ3egRTRfn3kA49QKTnMH1MvQWzlhSLEuszLL/2/INF/UB8go/OiDXqYeDW+Lck94QQtfkt1oZ2UrKLLrfJD/sg8iXl5gCnWMGKBtXoQ55oXkwtYtUxrn8/Jn3CXXEWH6WoSeOLAr0spVdEWPz/Ph7z97W/jqKOPZDzOxdi4EkgMqoHavGvXLp7x'
'~$b64_amblem += '9F9sjL8s69p8jzVDImpAo+Foy5ik5uQ0RDc1dcPKYCVg9BYlibdOiPZ0ROmK0jcqM9YzlUIyGHPOf7mAX//gx3nYgRuZdQXTidI3LjiMCb+TSHgsi2KrmqGVejVQrE7skpTmxGqZCHXvot1U9N5rr9vn/vvv4znPfg7Ly8sYY2pCWiULM85zfvGZz+D5z30+C8MdkTinE11gJlS8Vyp+NF+XGpzgT29JuXfe0skCdpwPhF854X5eefyP2ekMRhwqJZ4CxTFmiXWsY18OiHpP0l4RayLF4Il91u339/GD7N8/7fUq/yv89T6rZM2fr+OwnlMVs1KVVWSvOZVTx6x0uUa+wZ/Js8hZoitTgDLQeR6jL+FR7hks65Ce6bOVW3iP+a9h+XO7sdyYej2o'
'~$b64_amblem += 'Xf0Zay2DwTwv+6+v4PWv/514ZJuJJRMiQlEUPP3pT+d73/8e0/1ZyrJUI4bJg7vVPGqh241USM3MxBhpCl6QJuUJhpoaEQtkJtw6Egy5L0pHvExZZTaBnivYd599eN6Hvsj+J53G3IZ9uPXTn8B0DI3IdDDpajWUIhO7CrQ95GZkj4RfWyhJe3CStjhXayuqqpdu1uOue+7kgfse4Bm/+AxxztWKFu0s9BGPfAQf+5tPsLC4gLVJrUE0OY2q9QmxcotTlSanRtk2DoXxLxwQ0iABfCk84sB5lsfCD7euZ9qWeNUJ551hlgflgRU1j4iqliJmCtFrcx1cE9Mg/484Ac4xAB2TPnuDOXhtpmlh8Y3AyIqkf3J1Rdi88iO5hD/l2ZSMwoK5KLTdl7Wc'
'~$b64_amblem += 'y4sZatDB7ACfNn/IUHYHolvzPPfkd0e6qTGG0WjAYYcdwVv+6A/x3odirXrD42C6tVZf+cpX6Te+8Q2m+zO4sqBdv1QcBrPHsrlJNmZdiEc2ZoP+RLRGwhuTiJCgpKZBe7oGeqL0TEh/+uKZS2B96XnEc55Pb81aynzMQY89nwOPPISpPGcmgb4hpEB4EvEx9dHYV5D6Y/W8GgXEZndGu1xuXldrx2ObShGX65XO6VRvmr/80F/yvve+T7Ms0zLOIyDh2pdFIRs37scb3vg/GJdL8YTRCe3bFbofew48NRoU9BLhQ3ek3Ldo6CRRcEvA5cJrH/FjfuHgO9lZCtaEqTWLp5QBfTrsqxtxlBO9g0hMwSLP/vvSoJ/oAG/iHHchF5qO9p83rWtACjEr'
'~$b64_amblem += 'sq2VwoThr5TM0eVqLuVd8kKsCCndqMxmGLLAcfoYDjTHMmLENFPcxN/xffkYXTMTG14yOUnfkitpX07vHX/yJ3/M6tWrKMsSacFF3ntN01Tf9ra38f73v69Ge0TMBDZetSnqE6Nt7K1jtcmn2+lPSHXC1sMK+w+pSopGdEfpEnL5rihTRnXGep3xORvWdDj6F385vEznSftTHH32Y1nlYCYJxp/h6cQiOqRBsbjGY9A6768RqaYGUAnUgAnATCZ7ZK3XV22/iQHEq3bSDq957Wu57bbbIi3c1+PcNkkoikJe/JIXccbpj2JptIBEKofu5b/GXmimvqWZEsyMsnVsef9tFjohpwsEV8Xn8MazbuG4dTtYLhNSKUGcCA4nQw7iADLtrthiGemxImev'
'~$b64_amblem += 'ZvWBP2lWwOw9/VEjiN7D4UdPseoUq9YXWlit6APaZvmEF2eiUMkMPa7nu7yDF2JUSenWc7w+Ct2e4Z+FL0NcSgQ+x1soZNRIX0ysiNhjuhprEwbDBZ773Odx/vlPC6mPMa2tJKpZlvG9732f17zmtfQ6fdT7yoC1heXX0TCiPWIiBbnFNq/ybBFUjEYpIJjg+1gzaaBpMH7JRCUVlcx46YmnazzTqWE6V/Y/6UzmjjyOsixrAa2Dznsyq7swJY6+OHqiWt3SqriuYNZqdiBe/6YekGavUFUfhPuE17Biu5O0qAsSm3qKkqaZ7t69S1/5a68MfKi4raOWf/FKlmX8z9+/MNiCn1xMUjOEpNnQMxE2W4iUUyW18IHbE3YuCVkSiNUiAQWbShx/9Nhr'
'~$b64_amblem += 'WddfZuwBcg0KFQUz0md/9qfUkhUvq7Bip9WkZ/8ke/8JJ8CbDMAU/f+ygQNSgymFSkhKV7yg8MHjmKHLHXI9bzcvRqXAktUqwwoUjNhXjuQEeQzLlExJh6vlW1xpvkBXwsK09laA5kI10wUihqIsWL1qDf/z9y+Sps3ZdDiNMczPz/Pyl72MsiioRhxjtJ+I5tI6N9r9BjMBewZ7MdomoGltZJY26S0YZDgFPBlKV7z2RbVvlWmjrDIqqw0c9vQXxDLHY4wRDzJ7wiNYs/9aekVJT6BjVDqmOU3SWAgn0hS/thm40coJRJgs1qnSt5ZQu1Yrtmk1/aDaCe+dZ6Y3w9e+/jXe+3/fV0+WVXxzm1jKopTHP/5xnHfeeSyPF7DWsFdxsIYu11Ktbt5j'
'~$b64_amblem += 'j9KznruGCZ+820IacxYD1ihFadhvZswbzrqGkhHgseqxQMGA/VhDJunKFekatVgfz0+IqHtzALmIi9wFfDzrmt7zutLHUcakudKS9xOpj6ekQ48HzV28kxdT6ohM+7XxVxtaxgw4Ts9lNavDkAPwRd6Ko8CoTGhAw+Tm9+qaWWPI8wG/8Ru/IYcddmiI/nFgsO0Ar/+d3+WGG29gujcVor80eW5jFA08ODm5VWULFb+fVt6vGFSNNJNbbcZnEg21EyI/HaPalQCBTlnPaovM+ZINB61n/WOeFku20GjSsqSzdh9Zd8xpZDlMWegHKFVS8ZLG1MpKcxNU43Oq65DIShXTSov2aNrBBIlPJq5JG8dXsiTjojddxINbHgy0aCYpFYC89r+/BmuSSK+u'
'~$b64_amblem += 'UKAVWzqVdgK05/pWgmT+X96ZUJZCYpsnaYynGAmnb9rNy0++lSVnSMQhERbtS8I6VlPi6yniODIJcCYc1I3EuL9/R9iFkWa2mvLkKVYfpeq9ozC0qK5ardPB47TEkjKQnbyTX2G33h/VmMu6IK5nX1U4SjczVuhLnzvkMq6Tr5IxRUkZyaOTWsVtaMkYw2g85KCDDuU3fvPXAyvRmPaboZ1ORy+55BLe/Z73MN2dwjtXaRpoXQDWKVAwZhtah2oirh+dIOD89eRVO71oFcISCrKk5Qyx4UVHiEVwwPSnUZlODb0xrD/7SaRrN1DmuWgl5hLbVRse9TimgOkUpo2nZzQ8Viysk3j6JECKio0OYJvGXJ0aVciV1CdEIPA1KSCtukbap16NvHWzLg88'
'~$b64_amblem += 'eD9vfvP/UmNMGAiKAdwmgXZ+3nmP5ZxzzmEwXoyKGc0p7utl5bq39X31/UpVutbxw+1w2TaDzcC1lL+MUcpCeP4J9/PoA7aw6CyWAgmcWfaXDVhs20ENihM4dI7lY/bW/N3LCfAtA5Ca5DGr2CCgZS1NMtHUaJZWWOCDvIb79QZ6Mosjr9vWVWFSMmaGfTicR1BoaPt/hXfiZIzF6sp1pBPLUSvozQily3nVq17JmjVr1LlGarAagBmNR7z2Na8F1YCQBMNu0hqdiJItFIeWkTOBsUsdMavTIETfRJBkIvpHA423joGuQbpW6VtlysKUKLNdWP+k56wYhGzettWnnsXcakNPHN2IBGWmaoKFj6aVCtkVzzcavrbrFBPnF1o9A5E9hvYDxCv1qqhw'
'~$b64_amblem += 'db1z9LM+H3j/+7j++us1yzJcVO0QpD4FXvWqX1uxiokVEvhtETT28pNwipVq+Nhd4aLWlPr6+AoO8eqzbmbt1CJjVRLxqBSsYYo5naLEtxWNSsFYMTx6bzZv9ob+AHS097hMuzicsKLJUb0IryU9pvm0/H9cz9eZYX2M/CbK5JW1fv+YAZv0GNayv1iBe7iFy/kMKV0Nv6Mrat92N0ARI4xHQw484CBe8pJfrodeqhIgjABa3v2ud3PV1Vcx25tG1auVFZCmaVIgqanKrRle6jHGRsWhlWsHukOYz03ak15VD6BCf1AyadCfnoG+NfRyx5qjjmbqlM3ivEfrrfACYoOk+uHHseqQQ8lKpWMlokBacYlCZ9hUhXdFuWgacGYCodLmNAgpTssxVOpa'
'~$b64_amblem += 'pl03SF3oS2VGaZqwPBzw1j9+6wS7vVqw4ZzjCU98gpx04skMx4OQ0rVnvrXZVqMreg9tWobTkAZ9+QHLwkjopHW1DyYsTs9VWDeX86tn3MrIg4gDSiyO/VgT+hFKNUcscW72sXuDQ83K5pcg+iL+z8E9pk8PmI0zDV7raicoKZiWWa7kM3yD99DXOXwLiy0krz09ZM6Ow/QUUm80VbhUP8hIFmsZvIbfqy3iQ3PdjDGUvuBFL3oRa9asIc/zWmLROUeSJGzdupU//qP/TS/JQgcYI80klbRzX6kNeIXh18Yu2iA80kCcFc25ysGT2JU1kfWZGSLPJxDdejGF6aH0rWgnh9nNTxfb7UFZrFhEAFoW2N4Uq097NN0CelbIjGrXBP5QGgts20p5bESf'
'~$b64_amblem += 'TFTRtvVzQpOVp0MQRq+L+IpKUSFKodRTNRNQqah3TvtZj4svvpjrr7+eNE0b5b/4HnS7XV70yy/Eaxl6Mit0R1kZ96uFKC2JDA90EuXORcuPdoY8sjoBKgQjSaAYC+ccvpXHHX4/y4UlMUFraB87Q5esriZDXBAQOR7WT6/sCpu9Nb+mWbN5lvVTKlqqqPhqQbVWO7tKUlIe4Db+Vt5Cn6mGEqdCKTlOStqyB4LlUDmNRGDJ7OaH8gmMJCuUvxohhwkmoQj5OGdubjW//OIX7cHUDGJORv/ve97DfVseoN/t1vIrkbYc1RWkGVYxtCN94PEYERP4PM0gC0RKQx1pG7iz9b0Ae6KB7oB2jKdrtE5hpiz01cnUqpTVT342LYbfnjgvMHf6efQs9Agn'
'~$b64_amblem += 'SMdUaVCVZjXOmkQ4OQ2D98HQjUwO5NA67dCoMlEzWkVooN1I76lBgkryo5NmLA2WeMfb3zHZpmy26+gzn/lfWLduA+PxsKFEq66gzugeqiHtUTQT2WxfuDs8eZ2o3kMtIZHk/CsPv511/WWK0oCU9NWwjpkAoYY56agmbTetwexRB0w4wLFsU4BMsnMzenh1QfW4WnkjobqXuGztE/w+Q91BSqd+XC+enGEL5gr0pS5z7KNHYQR+JF/mQbmNjG5D7pQVO1/alYw1FG7EE57wBDn00EOlyAuJLyygFFlHt2/fznvf/R6mkgz1vjWj27zJK/Pj+LlUxmyBVITUhI8xrZHEVBRnJRXfMqjA308i5blbk99C86pXc39gOrX0CmXNKWfQO/okXFkixk4O'
'~$b64_amblem += 'qoStHHiQ3rGny9TqHh119Ax0YjMtoyHEJXHG2LRmj1MRyQSxqDTD+FqfFEYq49fJVC8gSGJkYhNrjQpV2y6nsh6fvPiT3HvvvZpmaUB9Yv2V57ls2rSJX3j84yncOCpysEL6ppUOMXnaVw7jY6r0jfsgL4QkCU5gKgRAAns998K6uTHPOeV2lr1g4mD9eqaQydHZMuiI+tNW2n3bAeRZPMtt5sIkoXdaXF1p2vrwoaIv6NHjm/Jh7uByehG/N3GZQi7D0M1tdkFTas60rmFa9mPg4Qf60RVTQpMAqLRn3qXiABl+6ZdeMIEaSDx6AT7613/NXffdS7/b1XCEq67g6mtFIEua6CftIrLNtgwRXerCM2lF3cQE/kr1OOmKWyS+aUd8VfzKVAJ9YPbx'
'~$b64_amblem += 'z4mLwNze5/VE8GVJ98BDde7IE+kW0E+M9I1KV6rHDU2xTDQ+D20oEhERSmjqg5jvs4dDVJymdo1ZpUYtkl2NCqnSzTK27dzGxz72sfBORGVsGkk9nv2cZ7eK43a/qFUIq07WBkymvVkCN88bbl0A0xHUKGq0QSUAY5WyFH7hmK2csHE7S0UCkYDZIaXZthwVdEROWdkPMK38XwAO44DDOvQOcxQ+LtFsxI4o6EiXe7iO7/ARpgjGHxRpgoBSLkPaBOaw6iZnFRuZ8+t5UO7iVr5LIikep3vRNGmY/jEUjcZDDj/sSDZv3qze+zibK/g4C5AXOR/54IfpGRugOVpShOGmYVBF2kiKTqI3rUJWKuxdJauaUCbCmyJkEX1JJpCZ5vNMqGHLjig9K3R9'
'~$b64_amblem += 'KVMHrGH6sc8ISV9FyWjtPKg3zfuwuWvV6WeTeegZoSvQwdWPmYmn6gsk9dRZg0DVjFGaibR2KlRpDUWoV9tIV0OriJCwNAiYeiUTy6c+djFFUWi1UCTKZADIox99FgceeDDj8TAsRGxJ4U8uQpzg+Na+oBqe88gJlz1oIA0nQODiaP1kjQlLPhKjvPjUO7CS4xV6YpmlG4lzDdnDqj0hviy3lxMg5P8zZtUjpljVVdEycKpaKRBKKTlflfeBlhiS+hUYLLkM0Yj/6wp1t1XsxwxwC19nIDtIYtokE40vrSuG6vcrYasnPPHxTE9PUYbBbSo9HWutfu873+Xaa65mttdHVKUZTJc60k3k8JG0ltKO3Fp/XaEtWcTxs2jUXSNkk05Sc/VDt9bTibeu'
'~$b64_amblem += '8XQjhaFrDJ0hzJ79ZNING9GimKCP64oFfpXAaueUs+l2QvqTxXmCrnhJRaUjoTdQO3HLETKBTmvSLK0pGu2TTElUozNER6B9GtSng9TOgSje61S3r1dffTU//OHlWGuDrEqsA4q8YNWqVWw+5+wQHGs0aC8KBrCXjkCF4YTvfG+LNlNH8YlIWvE/FGOgKIVjNi2x+fCHWCoNifGska62BqQrLtkR61i3T7sOME3+f05snSWnh5y+0ur3eA1yphldLtcvcIdeQZd+nMkMSjglJWNZph4hqVefhtucbCC1cK185ScoyE1O01dE3wCzWZ761Ke2h8Em/v3txZ+gdGVQXw7XRqquaKWjY9scGkESFGtUbSvtqajLmQiZSCw8icxOX0f6zAQD69T3r2BP'
'~$b64_amblem += 'jc0qT4anK9BF6KgnTaD/2OdMDJBXaK9pJFLrzp8DusefQX/f9aSFp2eFnhF6ErrDoTD2LXg0jF1W0T8hnkrxlGr6CGAlpoiizSmINDyjGjmqeyT19RQJwl3DMudvP/HJlTT1asu9POUpT96jvwErKDQrJtPqvDZKvSBw5VZhXIY6gHY/oC6OG5j0mafdTz8tKLyyWnqkJBFREREoBVkliRzSDv61AzwrwkMJ6SmhVe2kQf8dFsNuHuTv9FN0tIvHI3G5mWAZy3KgN7T2zrabHqvYyG4Zc6tcVqE/Kiv3UNc0WmpC63g85sADDuLhp53WOECMD2mWsbCwwDe++jWmbAre17IkMT9X0xSLkkjTOU0FyQTptDu3FcpiPGk0/uoU6BgNUT0aXzd2Z7NY'
'~$b64_amblem += '8GaGMOAeB2B6BrqCdK1Ir/D0DjqI7ORHS+C3mEaupFbJ0xZkJkJRSrJqHdPHn06aQ9eagChZpW+0fq4d0fqU6tQRHxJRraJ9u4FmzSR1o8rzExNFuGAP+DeALxFNA1Gv0hXLJV/7GqPxmE6nU8sbV535M888kzWr1zHOx6zY+DQJirZh70pISELLNbFwx7xwz5Ji0gAONJyWhphlrFI64YB9Bmw+6iEWXcK0JNIhwdcaeeoNgvf20D1OgAu50IDoL/OOTamkxzhyKvw/OENJJh0uly+wyLaozqwt2pQwliUqukR7eLF6obN+H+7y17Gb+0nptMcb91znFS9FmEYqOP3M01m1elXQrYkb96ph7B98/zLuvvMOpnu9CTpA601WW+f7KkmreVTn6dXA'
'~$b64_amblem += 'euTud4TYvArG1jeBxNYzIb3JjI9O4YNRhtSkjv5dUemCdEXpJYZuCTObn0YyNYPmeYz6KwtAWSGX7gBk+ozzJJDiJDw3o5qI107tgNERogNXzz8zND2DVgqUVgW0meQvRbRME1NLMQZqiLQGgSoqiXqmOj1+fOut3HDd9QDi4ryAEYMrSw444ACOP/5YnC/CZF57GFhbe9JWDs+0vkqNsFzCddsMdGLEtzWzbyL6a8zsn3LqffQ7BdYn9EhqYacoGYnAIXs0woLmJ3ST2YMTOjOKc9UMv8NjSNiqd3G9fjNOddVUKQQhlxFOxhgxyh5i53HRG11u1cviHzWTM9LVckiRpgoKGg0KsPnsR1dcH5k8UuEbX/saXj2JNZPGX6Mgdf6vKU1+3DEBvsyM'
'~$b64_amblem += '0LNx9DAOrkwZpR/mdukbz7TxOmW8Tolqf+LnGhtdvsbpe0alisQ9K4HOMGOYevLzxbcGKar0R4xBbFKfnE0zMETS3imPZnrO0hFHZqSuUXrSnEi96IBZLI5joSwdU9Um7bqF6vlJR5BA2qMm17VnjiOqpFW3u0KJBMjShHEx5rvf+U6TBsU31cXgdNrpp0cKi6l/JhPNg3bnX9vAYWu3kOHmnT44gI2UXNtKfeITFaMUpXDQ2hFnHvYQQ5eyyqaTkklhyu6odv5lAI7hhnAc+OSwTPuB3VwrPDpSMq7j24x1ARtzfhM/gjCUhYlN7tRj1K35eM25nR9EdTA/qSEmKwT9Y5vclY7EZpxy6qmRCiT1xpYkCQrHl1/2fbpiIhuyanaFOqBmZ4YIL2ks'
'~$b64_amblem += 'WjsR0QlNK19H+8qgA3TpmTaOWeN02oZB9SnjmUk8M9YzZbWe7uqa6nOVqTDzG7B7a+jmytTxJ5M97FTUu5r3X28IMQb9wefQh+5F4j6yUOyF/bzJocfQP/IIOqWSWqEjSNeodMLfq593VXxXxXgWHSKcCpUjhHQuNTEdbFI86QrSEZHgKEISIeIo86KmJclefZ4iXPbd7wZdTmNaahPhJZ5xxuk1VFqLhFT6JtKai5RJOKSaOal+66ZdocCpFQfaTlAhQlWupvCEY+9H7ICeT0kagl9FiTigTYmI78Y5YfjdZ4cnpFG/zaMUJGKYl638mMvpSr+V+giWBEcR0p+w/1d0BYkzivezxHYekJuql6ntmdvaIaU1pStCXozZd58NHH744RH3tXWxZQw8'
'~$b64_amblem += '8MADeu/tt9PvdhDVWpOn+pgapBtvqany3BAR+xb6VuucvjL6YLwuGLtV5qyyyipziTJnvayynjmjzBhHX8L9w/CKZ9p6+ibSmC30DGQFTD3mmZgkoR52banYGqD84IWqt1+rNo5A1yLxeY7p9LR78iNJioBC9UTpAl0JJ083FtwdoR6g75nm8y5Kh4pN2qR6HdM009J4EqYTUi6xsyxR2l2avocRAe/pJRnXX3MNCwsLpGlaly/Ve3rsMccy1ZvBleWe6oGtJSqtNsEEX6j6+s5dQWHEZLRG7ya53WqVUAYKx2wccPTGHYydJW1pdkcka01LLU5iCrQt2m16WEh7nKiGVTZGE27Qy1jW7SRkE3xxQ0IuA0rJQ++6luptT4F6UMs897HANgyJIroX'
'~$b64_amblem += 'rTqpB40qiUOvJYcfcQTr1qylLAoVsVpJGwLcetNNLO7cSTfLEPV1I6gii2UtjL5Cbro1RycY6pSNzmCUKQnRfc4Eo19jPWusk7W2lHW2lPWJY50tWWMLVolj1nimo/H3JAy9T1noScjXe87RWd2je27E/tvEN+/BWtztl6u/8iq4+bLYH2j2klXO3j31MUylxOJbmKrnhX0tndKNdUkvnkZTJqZqtjqRgrPUNUtV+5imB9KGgoOYlzRDPjTBpXLUTpax9YEHufOOOycgPWOMeuc56KADOfCgAyhcsYd6Ka0VUfWkYdUHqcXEw9f3zwsLzpN0QBOQRKMjxKq8Ou5T1FuULjz2uO14IA0rG8OMhwgWM7uWtVOV1SUAF3NBPA7MQS7IToiP27mHLHI7'
'~$b64_amblem += 'l5NIGvWJQ67txamqYyjzyIQW2EotyHBSbOHHjGUp/nazclf2Ih6prdnV4449DqeOcZ6TWI8YUVeWOGu58frrKcqS1Eb5E4IAbdIorFW05UaYKqo1hA5qMIAEH2kQFXe/hetrfCxjEBt2/BbOU6jg4ptlK2U3A10bqN5da0gHnu6jH01y0FGB+iCmRfUOuXRxyYdxAyG56QdSjbJWCy9RKEHS4x6hvQ3T9HYuMU6E0oWBwEKVUsNCsUSFUqJ6dPwYniM4CfcvVfAYSgSnUIpqqUihSuFDd8iIUKo0xLj6DWkBVQhOFZtY5hfmueXmmznu+ON0PB5LYm1dpXU6HTYdsD833Xxj1GRtn/JVtJdGVFn3HNqyVtm+jD40EJldLajXphguYrT0YdZEqzej'
'~$b64_amblem += 'hNMO3s2mqTE7Bhkio1pVE5E5ReeAxYB6hlen5/G6OfAHhE3rXhAlIeNubmFRHyKVrB5uAVGrCUNZYihL8YFbCfyKdS1WDHfKdZT1cgvaF0ImxJ5lkh5y+pmnY61lamqqJVQUNjXeefvtce+s1LO7FR05RK8IAxIK1I4EA+3URWFwhCymCRV9uWerFAIyVTIj2LFDBg7tQZ4KI0cIFTFapQGooBMdrJeEPkLv8RdQUR/UJtSLkm0GwwV1l34aM61w65XKg3eJ7nswlEUIbUaQskT2O5j+kccz/P5ljDPD2IUeQxnnNBP1dNTUEuoOpVQhRyk1yKt3NKjJORylCoUYSkRyX8k4RqdA1Shh67LGFCGu/vUS6WCVmJgxOFTuueuu6j3a42A/6aST+NrX'
'~$b64_amblem += 'vhbJRbH7O7kkDv0J2rUa5NR1qYAtS8IR+wWjR4MjiFZ6bxKcIF6PcSHMzTgecdhurrh2tVg7Qr0oog5kRpJsX0ruAyS5kDfJRaAbOXSdxax2lDGqBSu8S64O8FZMm+I8gIgaRrKkiKtLCZmo52ViYcCi2UozgTqxAlwnFSvDhfLekdiU73/3uywuLoQOMIL3QaMmTRIu/853mMkyUBcif0R5qoZQxzQNoa6JDaS6iQQd40k0OEIvphQdkVhUBofpJYbewDN98inMbX4iuz77YXbecw/DxDB2ijMh+zMoHSOxOSZ0y5LZg9fRffRTYvpjaw9XVyKZxV91Cdx+L/Qz8i3zpFd8k+TJL56EB71HSaR7+mO0+73L6BhD13hKHyK7McFJfQxPUSoxSicG'
'~$b64_amblem += 'o3UqFCrh1CDw6Uv15JjAZUJwEu5TKFKgakUmTgUT9xJI07wQ7x2rsg7f+tKXmJqeZjgckmYpxtjQmEwSbr3lVozYuJKJFbL5skL5Rttax62muLBzpJDFFEjjsaYtErKpgP3ABESRRx62m3dfu4rcm2pFtDdCatStrVOgGgKlt85i+6rqVLwkJCywi216L5lUnWFTqQrjxTFgvo1kshed6HZbi6bHPbG5uT4yJhIpDdvV3/Wed0/0CDJCw0aA1Z0OM/1uyP+rIs80TZ8spjRZC9OPaE3dPEptNbpIq5AMbNCuEfoeZg/ZxIZ3f5FkzT6sOucpyAs3s1AWDARKD94E105ijt5PDN2Bp3PWE5G1+1YRXVVVWvo8Wn79r3Aj8JlQjkEv+yrZk1+MW9EY'
'~$b64_amblem += 'ESA57bHY/pvJvI9QbugYZMTnEMkqDih9s5Xdx9RnrDD24fNchJEKuQanLVQoqBwgOM8wGntJNQctFJVGZEw3vPdMd7tcddkP+Oq3L60HbldupOikPVR966hvcZ8m8v2VzeN6Z70EB4jpT70HIxpDhVv6sOrNWvAlHL//MgfPDbl+3tCxDtW4/lvN6urqJlsjBNrBbkjIxIvzilqwbONexixjNcVLUcP0giFnTG6WIyhWSbhNzvJKXAzdQoTCvoeJVbysHP+iVmgA1s6uqYv9REJzpEYrvK/5OGnMwTtGY1rjyUSYMsp0NZginqmY4mQRGenFqJ3G1KVjglF1BKY6Cd3FMbMvex2s2YdysEx23JmsPuMs9JvfwPQtw8KFysgECLZyok4Pksde0KIK'
'~$b64_amblem += 'NLQfzTJ0213k3/sqRQZuXOAspDddpgwXkd4MWpaTDLPDjpd0436kd23RTIQyZEiUqngT2yMiqLE4r63tvpB7GPmQ1pQKOco4fp2jDKMQb+UIuResD5NveXSMJMAXwVE8GK8YVRxCf3qKA2Q6brKB3DtcxMBL5/He1U1P3xr2WLHQdmLQPtCsG8fYvhzeIDG+6R1Vh2oqiA/Du7iwtKJAmJrxnHzgIj+6boZeyJLUhO1u6+oT4BzO4VIuQo3MiZrI/AxPcjv3RreK81RxDtRqwkgWcFJgNKFR6qya+sFDR+Ol/9eCjn+wUrXUQ+DRWAn04m4Lz8aCiYtgTNXQSaGXwpyBDkIHImIT0p44wBJqgzgkkxHouN1Fx9TJR5I99ZehXAATNpdNP+4CRt/6'
'~$b64_amblem += 'RuBXuKBpI7H47lkhc470oAOxJ54dlmaLafRTvcNaKL79SfIti+R9iysdpmNw999DecsVyEnnoL4AYxAxqsUyMrOO7GGnk9z2Gbo9izpHokrhQz5sU4Gxxy/6qOsTbrnC2EESFaULhXG8brnCwEMStZcXNfBuci9SiOC8krsyKFQTnG3sPCNXpVrhsUYx6rv4eck//18WTo16LcnCOEKfaZP+qG3WYlT4UktJREnhzIOX5b3XTUeWpa9gqqnq03qTXkk5Fw5RUaPCWEbs4H4MNpZW1Vxa+HwoC3HkpFGrrLzAiJG8HHHGGY9g8+ZH41xZHQkRAawoE2FGt2r+1nulVkyDiWpL+DWcNVVXt+LBp5Ga0NMRST5PUizQLxfp+x30madndpHoOIzUWUua'
'~$b64_amblem += 'dch6azDpHDabJk1nsMk0xnSQpIPJppBcSE49C+w85DmIDQpuZz2OqU1r8Dt24o2hjM89MZClhnTRkz7yScjUHD5fRGzWdPuM4H1B/uW/oRQofCikEzEUwxL3o6+RnnQOqkOENEQ6N4a0R3LSo8g++xl8BjoG8UJaMf3GnpnDDmXVE5+DKx3YwJR05YCiHONciS+XcW4JXy7ji3lcvoxzA3y5i7LMGRWeQQ5jJ5SmjzOrKexa8mQNeTJDnkyRmx6F6YDNUBFKH/i/3tiQbnkXBTSDVbj4PovsfZFEnfuqUjpHJ8u47Ps/4LLLfkCSJHEvgDIoWlzuikod92FqHCQSFE1ih13DcXTS/mPWpiVjJ7VwsKjOTcCgQSXXrjUYSkoS6bCbh1jSHVFmoqFD'
'~$b64_amblem += 'WxIKxoxlObYWWlzuiOdaa3G+4FnPeiavfvV/41/nXwFuNyw9BAv3wNJdMLwLlm+D5Rsh3x6XZyp0PPTG0B1Cfz301kG6Gp+uwXQ2QLIab9di0jX40qCD28BMhfBTLmI2bKJ7+jmMPvUpOlOiiQbJp0SETD1pR8jOOR9ljGjRLPTyHrJZ8bd+X/MbrqboGAoXwktEBBn84OvMvvi1CGPEu6jDVIB/CHvi8XTWJKhzeNskD9ZC6lP2+/330z1lM7AFWACWwe0Kt3IBim0wfhBGW2E5IUBZu2FYwNBBIaFqJnZaO2tg+mEwfRz09oP+fjB7AEzvC8ytHCjc2wmu/5R38k//7M/47ve+Q2Y6oEEwYexaja+Y/9ccOpVa+LBKtY2Cc8L+q0sOWTWSq7f1'
'~$b64_amblem += 'mLIq8WrP7uEAojIX+sPBY3fxEF4CDSIIXIW/YUkZy+64s9U00GhTuddBfDQa45xjNBiSpK0lddWqHA0yHcqK6ldaD/gT1Kdr4pgvwY2gGMJ4J7K8DV3eiQwWkeXdMJhHBwPIgxBXaJhoeMO787D0QGjXZgtoNo92FiBdDXY7LplF0lVIOgd+iEqGaAY+ITn3PDqf/xSaqBRxAC4xgh157DFHYY47CsYPBafx8RqVBWRd1W/+FW7JkfcScnXh/XQeNZDedC3ccyMcdCCMluNVL2Ewxh6wlt7hh+KuvxVnDVYUFYMsOFY/45l0TzmacvelQUrcLQajLxehnIdyNxQ7YLwDHe5A8t2Qb0GH20PekgdJBvEmUmgdOhoi+U50tAWd7iHFNJQ7YWQhG4Pt'
'~$b64_amblem += 'ojaN+th7qhnrZILfqvNUtLVSpqoSS+fodDIWFhf38CAvcWdsIuACHBsPFyr+QXtVJ1ZwHrKuctx+Yy7f1iEs3xUCbLHCARTfC5E87HZdlO0YTWpFfNN6RkNZiBW87sFk1hXMTmstNk1IkrR1SWQFWFrBAdLigDBBf56QTmivXjWKkiI+B5tAkkLSQZMUE2X6wiYJUztXDbeqR3UJXAd8ivgUXIoYGxoq3qNlgegINX2wPaCDLg5JTjiYzkHrKR/YFgwGSFODWfakj9yM7SlucTckXRSLIehqMn8Do0v+lrwT1qUWNRNYUWvp7h7hr/0u9pBfRMvtsWnvg/PM9DDHP4zs6ltxHcG4IMplZjJ6z3s+FHciuoD6EfghokuoLoDfBW4e3ALilxGGoAuo'
'~$b64_amblem += 'Lu2x665u1VqDsSZq7HiMTZCsB2kHtSmSJOF62zQug52kMtSQb9g7pXVnOwS1FZBPtTA9ZA+2XmLeDNTbWgw1cAXq8ciVo8WmFhCPk/3C8fvl6LWunkLz0kijtE6ABIeLUFbBgN1Yqfad20YvUhwDmY+aK9Js6BOV1pyHrBx20Qmus04cGjJJBmntlGodK+0Jqpp56EFXnr2V4EwU7/Kx+6ABBqhxujIojTkzDulCVehDQDfUQzJG/DLqBmBnEN8D6UBpYNUa7Omnklz8Zcy0wRUO6xzJjMU+4lT86MEwjOHCiir1wPQs7ntfY3DbFvKOpSx8wOs9pIqKRQoDxeWXYJ+8OURbY4MDuAKKEXLM4ZgE0jgnnQ4cvfN/AXv0HH73bYFG7QbghqgO0HI3'
'~$b64_amblem += 'UsxDPg/FPOQLUCyE7+dFeC1OW3rHMZ3w4N2KOF3pg6sPxD7bTPLoRLASnVzoFvvaqmhrW80EJb41H5mlaWX99aGRJhIVIRpap5iWyEkLRozrMSLfTjl8Q0FCGaSNAzmv3MMBHN6WNCJWI5awNZeOuK/FUsiIXAYYzF6x23YR2xJsDvf17Y6XskfXozXJr7E3XvUdVFc2y1qMypVqA+oR9a0JjFbTpEJjRPEiiHhUBkEVR1LEpPi4WUb8GOwYbAF+DK4HkqGaImMleeRJJJ/5MioemxrMwNM55Qjs4RvQ5S1geqhmoUvjFXGe/JLPk4+FkQ24fKAoKF4F8co4heWrrqTz4K0Bvirj/j6fw8BgDtsf5rrIwohuKtjpjOQZj0eX7oRiHtEc/Bj1y+AG'
'~$b64_amblem += 'SBkMnnIRyRdhPI8vtiP5EHXSpBIxrah0mbQsUaNh7FVClNf2ZEuL019BvKpxy2C110Ra201EJvRu/IQeUHhvnJ84jqSBTIWpjjZKxaYZkazXIrd6CvXCt5h0bFwNs6kjLwVrFWu8qzL3BL5VNyV8TKpGsoQjrwvgymctllyW8VJEQStfx3GpmPotErRXxTnHuChJvLY3Pa7ghLCXr6WOCjKBFzfbXNQ71JdIWUARb2UJZY7mOeJ8yGvLcKsLGa/hTVcfp4UKpDMEFvGahJZn4qB0YEskKcGOUTNATIZIB10cY47Yj+TgfSnvepC0bzF4krNOhGQZhmOwowhWW0j7+LvvYPTDyym6ysh5hpHTowguTPljE8PSvduZufEKsjNORJeXY3HnIXcw55GD'
'~$b64_amblem += '98FcdTdJqSRPOhM52ML8PWAc+BHqx1CO0HIZ8kUolqFYQvMFKHbGjx5K0FwixhkOD20Pq9gKfE7Cm1uUkJSoKRHrUFM2lWelVbKi9NXWZu9mu7u00hupQZS8KOk6R1GWsQts6qg109MWi5aWWFaU1DEBLVSvrcAYHHvtjLKm77l33sfRHNc+Ac4BLkLRslomnesw5GNiQFycpbFYEga6WJGK6ohfcbxF2ztiodfrYa1lbmbqXxD96cWP3dC+HDlIl8P30w7YTuALjBukAFFqZas0tNjpFOH3bAJpEuTHkjTeCtzYQT5Eky6YLhQjWCUkZzwMve1BcA67LsOccjAsPgjOhr69hvTHdOcov/81hg+NGPcso7Fj6ELXlTimqC7QDpIhjC+/ku7DD8KN'
'~$b64_amblem += 'd6M2EuTKErWe7GHrsVfeje+lmCedhIzuRctlpEKM3BDpKDbNwRRgxiAjMIsB0jU+7k2M1yGPGz6q4GUI12BqClathpl9YGY19GdhajX01oKZaycQP5V/lZV0O51mxkAN4GX1rMYjaoW04opdB3WUrYIwwmzXsapfcue8pRvYUsM9UqBKmlhUGMuwxkwrizbRY0dmsRYe3YPJUdF8vGIk4Stf+ipWDKVzJIltlk63SOGtBc8x1dHJwXdtJDRqPc8gCIREAVyDR4sBtlgm1RF2tEAy2kFS7CRxO8mKEZmzWFwcD4yM0URIszAnK+JJswJrFxEpsOk8qc1IkgzjE7JTN5LsPxdGGm0ejHu5IDl5X/QzBj/0yEmbkHUWM3gIZzJU0npeTxd3M/zKdxgr'
'~$b64_amblem += 'LBfK0FWEOmpGabi3p2NhePWtzC3cB74MaYp6tBIDPmafAImfezRysML8g8E4fIm4EmxBccn9FLtyxmVOMR7i/Tj0AUpHWUA4HIXCCUVBmAHEUCqMveCN4tKduKkfU3YWGZrrGJk+PptBs2kk7aEmIS9j3ZhmYZLca1TXanaRmWax1l4Znz6mPt4rxghf+uIXETE476gmzNfMxR6UaQ+Sxf3BK/eStRzD+bC+as1USUlgNDthYS8okOYV0SnXYbUxJY6Qh0SoZEzOKFCaq/w8GvHEBIDzmiUd+cpXv8RXvvrFn2qUSCLj0rY+rwQDusRurkCWGDIxdI0wkwRFhVQNHfH0hcD9NxUJjqjiMKDDINAZ4m06hd4A1py/jdW/fQZuWIbUxqSwsAwbLeaw'
'~$b64_amblem += 'NdirtyOnbUKLnfjcI0kanpkHej3c9XewcO2DLCfCoPAMPfXeXx9hdx+bneMUlu/YRnHnXZhNq9BxQUV2oRTMPh2KQ6dJHnckDLbjx6NQy5QldBR/7UPs+qMr2OFgoYCBix1bhZEKy04ZKYxVGKiy5GEskQ4BFGoY+ZKhv5eB3s3Ye8ZOGZbhcapxqhwYRIKmj11g/9N5mzVNukH+XoJ1rV9lQp2yF/LMBK1uoqSMnDQRVnfDhrpAx3E79zwBRHaqOsBSMI7Et3plERbLsuzGMUZq3k+DAlEXQ1ItSNNeZxojMjH+8pOorxXm317XE/YAC4mxccjdkBqJYk8h8hv1GJGoiiC1JEgiPg6+K8ZU082CE0tplMIKy/jAljRKLsI4dpf7JnTbSwM+FfyM'
'~$b64_amblem += 'kl7/ELMPbEFmumhhAudCDZr1sSfth79rFxyzChZ3oFjEJwHBcQbby1n+1tUsjmCpJww1GmDk41SZmUaO00iE5QXP6Np7mDkgoRwNmlQ7jkwmzzwBVuXo4iLiPahDS0cinl2fuo3tCAtTwnKpDHygPIwUhj4Y/tjBshfGbSIcATvXaoRcUxIVVIUEoRvYopTRccceOhoweieCU6FUJfdh4TdxBiBwgfZ8v7Ulc1MN1COi6j3eu7CORaGfGfZZExCDRjGoRahslRZardeUhl2AFTqJ4nFGgq3sqJ5FcwL4chT6meDIK63kqmrEqGVsBqj4mECIUqcrGvkuvqFFaJjc8qwo96PkRetVVBpw4ZMVVLnl0WAi+icx4giwX9qh1+1QxmaSRl6QA8rICHUS'
'~$b64_amblem += 'olYipp6JzUUZlkrPCMsmQIppPVkFw3ibthGtyEB2lKy56n6mz15PORQkzUAMZljAYTPImRuRvoPhYpA8Nwligxazf2gbiz+8i0EGo1IZOtGBUm2BFx8VGxTUeiTzMBBYvOpeZh6zBsq8hvZqYOCwDIa74sSdR8scyUrGVy+w/doFdqfC4siz7GFRg7EPPQx8iPS5htu4okpTEdniNnqtTgMovMchIYBEQt3Ya+hhiDA/GLBLf3Ls72b9kMJpPfDXiAJoGwjydfDT2EAonbB2DvaZ8+GNr7rmWi1dWcmklGZdbIuiNm2aXTWl110tmwookDPlvFcH6qSMK40afeDwwCMW6/1SwfSNVlNie9CgJQ4Ii9bTTbVculZHU8QNKh3tejooPHpZ5jzrWc/h'
'~$b64_amblem += 'xBOPpyxLUpsgXinKkk4n5at/+2luvvZa+t0OXsOGEfWVKkRDrnbSkLe0GhhBKbySaKX+LGFWAM9U2KqAi49H5JHs/v5Wpk83iIt0PJPC8hDmBHPefujSfOxOBshQVUimU0Y/upuFLTnjVBiNlGUVlmMkdhqMoBRQo1iFzEFqYfHWnbiHdgZh0bFrocQedWUcnXCx8C0RGbPzC1uZz2EpgwUPiw6WFJa8sOyFkTeMIkW6FENB9TwiWS5G99JLJMDFyB4AFfXaIKYYw+J4xFmPOZdHP/7xDJeXkSTBWIt6T5IkfO1rX+fSb11KlnZw3tWdUqlLxoAfRofQNhPMiKpXZP91yty0UO4Ok181dFvZW3tDu7b0qGrMVZkyXkGNww+N8Q/VJ8C3Ki6Ql+2e'
'~$b64_amblem += 'MirMu1rxjZrGCiNZqpF+E1cgV+NyTYurwYEjbiwrd6bpxNSXNPBWazOMMUZLX8oTfuHxvPglL947+6csuexHlzPV7+Nc2dDyWrmho5ljVdWochSim9VJBbXcK+N4jPswTaUadmNiEmHHrWM23LOLZN8uFCnYKJwuSaCPjoZIXNqhUk3KGHZ/5wGWXWAQDBQdqjLwJhSbkVBuY1fI+DB/20lgcXvB8NbtTJ88jcvLuPjT172OgFs6xDkkLShuGLLj+pzlLBTaix7mvbDghWVvGHohV8M45vmFCr4V6Usf3nmHVMho+FoCMuxVA+vYow4RjGG+KLjgBS/gl375l/f6Ht133/184xuXINJd0fWarFpXEomMgInV8+H7h4yzLMD6KqGQNpNusgBWnUiL'
'~$b64_amblem += 'UHClEjo/ftFl+a64xEiTDRyrgUo23uXCLt96NjVgt4H96cVTyKjp/FbKBTH1qXeSayzTA8BenQtxr6TUrM4J6qrIBKtC4jZIQK+44kp54YteSJ7nYmNkcc7R6Xb1yCOPJIn8dLQZ9aeajY1dXU+YIVCReFJQ1xGVRmaqYXDeR+NSF7rBEsW2Ogbml5TFawes3a/EFSn4JNIALBRB3wcxcYwj0EPzu4fsvHGJoUVHhTLUkIYMvVCoiSli6EN7DStFjSoDC90SFq/ZzvRxOeSe6ooKcbpKg7niHCYp2XVJznwByxksISypMu8Ni14YOGGshrGGqB94/XFmuJodbqU48ZFj2hMYq9UtiuSrOpW5rMsRRx6Jc46yKGsD1EiDufba6yI52e9F1lKa4nEv'
'~$b64_amblem += 'gzFVPnD8IRpqHN/6Pf3JNDyZaCrpxLC6oLs2HsX8litiCnQMN8SHKrc5itySpYFoK7GrF95MzxhHEXsA0Czb9DGFN6H7ykphoz123e35tVbL8Voi2VG26Pbb7wz8EGPVGCMmSbBBFFeOOfZYnZmeJY+rUKv+hwaTrFZk4n2Ycg5qGrV+KC6qbBQIpQl6lB6N9/eVhBdJlB1JgO3XONaeNQKfBwfAhKgvBpxBxWDF4JzHpsr85csszKsu90I6Uhl/XqUVavAaNEpLDZoiCcqoDHXI7psH7LezqA/aOlusrrAHST35LcrWGz1LKSyVwqKiS97IsgoDbxhhGFIXvVrNCscRSnExYDRGLvXS2soxKkfwMWqNx2MOOfQQjj3++ABNJ4lYYyl9SZIkunXr'
'~$b64_amblem += 'Vm6//XasJPVs1yQIohOyKG0mQXCkYF/HH6Iwag3o+zjr6VtlpNSDYRNEA/X1/HEE9PWhK66oy0g1b+JNCrCbndsVt1C381p676KGkgJPGY94WhE/UOVMawMv7d2zsfMUi9sVizmr9lm1kK3ZzB4kslO57dZb2LljJ1mS1JGl2lR46BFHsN9BBzIcj+IxHd6gwqsW8Q31sRGcexh7dKxoTkgF8pgSFBhyNYw0GOfQG0be6DDmzcteWCphYIWtdyrDuz3iChiOkXyE5kM0H0A+QPLlMAPgl2DXArsvHzO0sFTEfNzByAtlnM3NCbfoFDry6ChOcI0N7NyiLN9dYCjQcQ55gYzLUBPk4aMplIe+7tk6CPn+YglLJbLowuOOVBjG6D/GMIqF8CgWwaNw'
'~$b64_amblem += 'XaLSBPX8cKnUH0tVnIpWTuLFsFzmHHvKyczMzJAXhYDitBmIvOWWW3lwyxbSNK0S5ip6S7OVrFFCa/4LVlGWsG5aOHajgxG1iHBNbdFJBEiY5ElWJENKWBqGXzbCfRPiuJWRr2fLLi+6YyWPLWwHSdVR1tRnmTTgavlmFMqV+v/NfpF6IeeK35TJZRit8sirkqap3n3PPdx6661gDdIqklxZ0ut2OfHUU1j2ZZTqaJyg9ErhRUoNR32hQulFCoVcRYuIwuQV4qHC2IdbrsJIRQZeZNkLSw6WPQxR5oew81rBOKHGMvMyEMvyMeRjdDQOQ6O3eXY+CEsJLPn4GD6MHI6dkLsAR46r73lhhJGRwiDe5gfK/C1hBFFyRQpqSw3zPcrwds/9NyhLKSyU'
'~$b64_amblem += '4W8tuBD5hxpuo1h05xH6HKswrr5X3eqTKZwMRT1Fpk1qVAUWwjjlo845Z09E24eE9sorr8BrWF6oE83almp/OPSkkTCnGpSS3MERGz0bVxtcHk8Lzwp2MDXPS1cwQ2vV6RLmx+GLxOodK8VxVVF5D+8pvJb3a4MCU5mbUYuTMqYF1Nvi69XT0jZ40zoF2vpvMtFZlknzb1aaVb+sSFAXyPnRFVfECxtepVdPxZs693HnTeSv1a2MzlBFr0KrQg8pvcbTQHTsgzMUPt7qqGgYxsJx4E0wYBWGCWy9CVgKaAQFSAGaV7foVbmy4yrPbq8MNET+oYOhR4Y+4PFDFRkpMvJIrsIIkZEahhiWPSw4WDaw8xaNXSZBC625OxRhG8yD34Pto9CUWvbCsgqD'
'~$b64_amblem += 'eKJVef8oYv95JOCNfQN5VozU+nOdrAeqn9XRH2Gc56yameOcx5zbqEILE3T270Td0IkGkMgeUoiNRFAIcdU6VwVOO9JjO56yaAy9Zq22c2bfMvqqgeAbCHAxD23bzHDzHuK45/AmG3hDemPU/QzC52IwGqK4o2gW3GgjcG20ifsT/4mZoEy3kyKpcVxWbgeQFX1tAfj2t78dr50RH1+gtYHaevbmzWxYvYHROA81ftxi5hGpnQKJhZ5EUajws9IHEajKOVz1uY/D4Qg5JnRMvQmphYGHHlQW7wn7tiqDjJs668GScivcf4OyCCwX4bQZYWQUClIZqsiYJgUbI1Lh8oPodANvGCTC9gcg3xqQLIr4t6J00OheuPcGWM6ExSIY/2I78sfoXrSkUfL4'
'~$b64_amblem += 'uuNNChUpEXVU34uG3yqQfehYiwcRY2QpH3LKaQ/niCOOoCwKqfo3qpBlKbt27eLyH16JkaRW8quQkdYCw8Ym6iZoIxxlgHOOFxiHCS+8tpioe587a1Ynxo0APnCdto+NFfA24aa9aIPG7xi9BRESyWI6E6K7AfFaNpp1Qr0vOO5djLvYY8qz8vPIXZV6AYyhVsDU2ujb3Nk64lvJuPwHV7B7925J0mRiUKb8/9s77zhbq/Lef5+13l1m5swpnkPHSFdAUAMoKnLARlEEgwcFO2KM99pibqLGKOLVaLw3RXNjxALxCiZ6YhJRiApKRwWx0Tun96m7vu+71nP/WOstewavNcaS+Xw255yZYc/MnlWe5/f8ShZsuJ9y3FPpZgMQE+UblSVI+OWF97l4'
'~$b64_amblem += 'muUKLoadO1SyaBeSxUVRVRlVydBXiVg6TA9g253FixyZlFnEXDOwVpi6Xdk5DV3Qjg91/8AJAzVkYsoeZFgsSo0QpYYeJDSvMDDCVBemH4yvffn1FGtg0zeFHV2lo8qch9kcuk4C16gs6aqfL4slTtHk5iM3ZgBWc0Wd1/i6SXGYqo+nvyJkKGeueVHB+lUxoiqoxrrjO9/5Dhs2rqPdbJesz0dI5irjrMPUSLTwjc1zwx5LhGMOdNDTMsl+xDi0PP0LN3EWeRMalMEA3ZWKSUSnHjOerV/kDl1AoUh+n2NIQ62RmlG/iMHhSgy60L14ceGWiNhKUQoVKjIZ6QFqN0EZqym1uFNRUzXCKiqqCq1mm/Ub1/HNm4K1uvOu+H8kppHwwhf9XhRtSrnw'
'~$b64_amblem += 'fR3VoA7f1U+3eMIVp2GBffvaaakwVEM/LsiuC9PjTfcJbi7+Poqi2EXhyxA23yHMAl0XaAhdL1KcxilSGlSFjWbCVDZulGG0KelqmN5Oa/h65EGk4vOgtehvhId+6Ok2YDaDOV8vfaQcamVFeQPkiPpaqZPHDVGc/hUkGjaDj3IWX/J8hP5wyKP32IfTznhBaX+u8UUvKoMvf/nyAH2aSu8sI5B9fRIk1TGogZw4yIWjD3bs+ygl71dCnbK+95VwR5AAQi6AFokWorMddGqgNIx/8Eub2fVI9ugKMOd23ucY9hMaVutCS6W0S9Fi+wnqg4wDq0nYAGrjw5Qnf9FLFL6YoekxFfylUge/tLzEIjOvMMn90pe+XJ4OJQkv7qJTn/c89t93P3qDQQkQ'
'~$b64_amblem += 'lieXVuVgHsug8DFZUBqF6afTskwq+THDGkLUCXW5btmhTK8Lp73mWjhQkSTQ2QRbNsAggZ5D+irSD411eauUDadW1IOUip4w0NB/zOboPLDuYc9wOjg94MNgaP23lU2dYHI57+KkVw3DWLqlcdhVLO5U0byY+pblYNU3lQeFZ/S1q8ofMIZu3uekU09hr732Ih2mNXUXNJMmnU6HKy7/dwwW71XrEsg6tC4jXuBxi4iIiRvupCcGPYdzoMX15GtlTjXwqpaMrwnl49raOoebziGxfDuOn5KRu+gCLlCAu7lzoxe3viVjYkobQylPdl2APQUfaRe0wyMdQJRSavWe6Mk1ghZJ1RPUpTJarw69V6w0+dpXr2J+fp5ms1kqxIoA7ZUrV/LCNWfSdX2M'
'~$b64_amblem += 'tfh6TFP8u1/QG/narVAfBhXIRx4XSXFKD9WWi7KrwrQXNt4jldzRxY1gYOsdMD1QehDr+bAwi0e4BeqQY7wJfIlI6cChPWd0Lg/+Dht2wfaHBdsIDIzhDrjzh8JsIsxkQkdjzxBh3ID4xNIn3GjF2Kxc+CO3pKrEaS9OGC0la+Y3zuW0khavee1rRoRMIoJ3Dkxofh948H7arfFSBSYjruIjM6EqKzsOM10u7NZWnvskB/2IJRbGQ77YBHUr7bgXihsiCp6Kofm6GZE+wmTCrQsRq6IY0/NRcydrU6fpbU1aiFhfFSeCEVtaXmnN1jqXyBwN3mHl4i97iNqjhEe1gk7LJD8tQM7qoSGPinZznAceup9vfP3qCIG6SgQRB9evee1rWDaxjDTLynmB'
'~$b64_amblem += '1rodH0tFrxqhUq39gqseoaiLA2xKaFBLyNDQU2E+F5k38NADSjYdgis0vlr5HDx8N3RsLJeUwL/xsczRCnoMZVCBvoiG2yZumsgXmnMic050lxN9+L7Ir28o99wMD8woswrTTsK0Nw7ZhhHSzeImCA1+FMh5ja9D+Hm1NlMKkhMRVRGvxEf1WhprmR92OeGEEzj2qceS53lNwF7Zv3/20n9E1WNsGUuxYMw1WghFzFCNCIkR+pnhKYc6Dt5HyQdRl1ztxIA0RXNcof5LLnZCKBc1cGH07mlJMjTdu5XdWm+AR7qRa3iPAUglvb6o9b1WlicmxDcUAoQ41RLJGIYQPd/AaPAYs7EMshiMhibZaPi7qd8KCyYHIkZMWSBJCcMWjNPPXvpP0ZVYysPd'
'~$b64_amblem += 'itEsyzj00EN5/gtOY244j7GJlie9VsyZYqFrwCFCGRRnDtX008S+IJYJETZMPRoRnEgwUx7aCevuiZoXp9i2sOthYdNOpWNCQ9pzxaIM0GOAHyH3aKaiedxoebEJFE1jDxDwe6vzzjCfILfcKfSmhd4uuO4W2NWAnVlAfboRtg03jImUZSlLnUhmk+K2GzndNQIFxSS89qhuzbBxRIQ3veVNAoh3PlYhgfnbbDR46KGHufzyy2naNt55rYvqRR6hH5Tq9x/6wOCi9+Ljc/Ae76RsjUfkYGEmUAVM+sqoRHwpilcG+LtmxCjcc82bSgh0cTu+O3cqQOr7N6cMVTSxFZVZSaRZ00PX+2xHKn0atLBisViM2HgbJLEUikgRVW9gFtwSiKll3pQtuEqk'
'~$b64_amblem += 'VbeTJXzlK1/h7rvvptFohIR4rVhGAG/5o7cw3pogd67kSnlUi4PBa9jaHq2VQhXaUZREOdVNEAZCokNiH0AoNboqzCjcdXd0UPChY773B8qUg9lc6HgTS5OIyMTyJ0c008BhymslV6YVSS2L0+GuGua9kTm13N0RPvoJ0Y9/yuq9PWEWy7waOgVkiqW/gOKcqSzg8Uj9YCjQHa1lt5duDfXb3tiE+f4cJ65+JiefcjJ5lmNtyb4qc8H+8bP/yPTMFK1Wq0R/ZGQGVJ/SSmQQVJd5mgkHrvScfEQOs3GB+tFIsYpFNEqp0RJkDSeeAcln0XtmhDHLLfa95JHjv3gDrGWtB9jG5ttzyTa0pG0lHJJ4PE3aVbhF6dQQfsCh6WIlwdJE1GI0CRuBuBE0'
'~$b64_amblem += '9gViS4SIEtgy1UCtLJFKckQRFazNRpO5zjQfv/CT1WsogR5rjSXLMo4+6ijOevFZzA1mxdpkxH6vhI61uhU0GBloUR45goSucFTO4yLNFAkLKpywARI1dBO4ez3MzVoaS4SZrfDDB2DGwqwLg7OiKY1wp2ZqNK/RCwpkJq9ZmmeUkGiYRqthzlk61vD97cJ3d4jMGsuMS+iopVvD/IuNNfTBdjFXLaHOopnVejURYc1RQxpZIGAJnqZJ0uDd73lXSIBRr0V5oyiNRoPZuVn+4eJPk9gm3ntdWPrIAvfjuvjJYGiI0MuFU4/JWDXpGfbjae6rOr9AgXzxXUv9ex+dBFuFdTuRh/vKsoZe53Uxda4+B9A1fN5ey0c7OcMbE23g1Zf702ozntSjQcei'
'~$b64_amblem += 'hlxSBtIh8e1QAtHAklQlj8TNEEojFQ3cIRO9ekukKD6KIZoUwzgE5zwtu4TPXvKPbNq4iVazGaA3GTkO5O1/+nZZNrmCNE8DLBoCmeKj6LhEa2WllCVQ3Tgi4uHFRog4vQ7ClFXnc8OsGu6bg5u/rZgJuOVWeLgDM3EYNSjoFcXJHwdwmdYGUaA5UmuAS5hWiql03xu6GDrO0rdWetYy7y0dNXS8jdCnCd+nDyd/TvU1SuSrBhGXnjxagQVl36ijxESbWOYHc5xx+gs5fvXxZFkWJr+Re+9cyGy49JJLue+Bexhrjal6rc//awTIQIuREmCXCP+oOC+yNFFefkIGHQ3WKq4+6S1cHwpNSTX5FV8NMcgiNJ2hd+00yYyXuYNXZl9fWP9TWI0Wb7tx'
'~$b64_amblem += 'mF3Htf5gjts9kcbzhvRyUGvE4PFslftKMyoW2Js4cpbobgvD6RcI10a431KmqqmUA0BZNB0udrlKs9Fgam47rdYYz3r2M8nzHGOK+QOS5zl77LE7/d5Arrz6a4y3JlDvKxRiRJS/2GaoTO2oOV5UV5GIGYl0jpNkA5u2waZ7hGvvFualQGFC4zvAlA2pi6hSAbt6rYZ09YWJImW/Ug6tgoAl12J6LOX8oLytykEX5VzDxZvF15icqgU6JrWboCh/Khq7FpFJPmdsfJxLP3sJu+22Cu9cQVfHazAb7vZ6nHfuecxMz5CYpETpKjyPGho0uhEMhsQInaHlpCcOedMpKdlsHH55CTx6DxJDEEQjKhR3sUThh6SK5AGRc05J+uI/+wNjvzEt39zU9X/r'
'~$b64_amblem += 'dbEX+8gk+IS4O3p0rs7JBhbbUBH1eBo0SWjgVReRsENSfI9U5mgzFsueRrwNkogQWTFYrBalUUSLtCBTFBPjuhItCkvi1ypugU9+4lNs3LiJVqsVfORj/RlUZDl//Pb/wZGHP5FOf54Q31kZMVV8KZHawRIWg4wsRnGo+Fq5UkxU04KuoIY+CVsyw1fuNux0ho5anfeWrsaT2Zu4KMOiDT2FRvFJ1Vy6aD9e9QLUQisoCHo60ILNacphV1qiSpEiFHuLAtbUKFatPWoIT326E6R69QhvYyy9YYe3v+3tHHro40jTNFhHFoIjF8huF190EffcezdjrXG8r9GcZZSkIHXqg4ySZKworz0pg1Srb8DHcX2tQYk6oMBx92jpzV48MsWqwLzqzVOKMXqF'
'~$b64_amblem += '08UH/qJ3XMu1ej7nm4v44I5D5YRnG7H756ROUWMlYQcPMZRuaSG4MOEiJ2WZ7lGzU5daQLIp8Bypaw2oMUBG1cA1Cy0p7w1tNppMzW0XdcLJpzyX3LlowxFLJe8ZGxvjoIMO5JJLLqGZtBY4z0mNdlhnINUo21ILg6315FJTvGl9kCYGSQwpogWdYaAiWVGGEDZAHLKJqw3rtM4KE1OieMUroqUoJTBoittgBOEpvhdMJWEsUa0C849ln9bL5FAWBmMnFR2Vaom1lvneHE958rF8/BMfW5Rmol5JkoQdO3bwyle8kkFviDUJUp7+5e1c/D2+mmHYVXzUGugNDccdmvPOFw3wM74KYymy0ZXRRrp+qXuV4G4gqAtexA1E16+T5C/uluHYuP3DuaHb'
'~$b64_amblem += '9UiO1WbhjrimoF2L/0pCM1Lfgii+xURc3AvELREm7cs88zJFWyewJCTSxNIgoYEhNMZWAkokoUGWqsqvI0VSNkYlHBrfl7uc8cYyPvmJT/CDH/yAVrOJd9XlbY0hTVOe89zn8KY3vYnZ/jQ2SSpEI8wC1EfWioY/YyNc3rIVmbBGqCvoEcOaqDwlwI/zTug6Iz2/YOJbix0qprDh6xgJh1tFQItGdhULk0DdHmrg6w89Fc2h1vCmWmH+Jc2DgsMf1FsF8rWgg4uQ8CJmmYgIzuW02y3+z//5SEB1vEfiJkXDjZxYw4c++CE2bd6orWZbvS/S6ir7ytA7RsBTCs8gKTS1GA3P+abTBiS5x7va4Eyqo6qcAWgtblijLNdRzQBElBx/8zaRXY7vbe+m'
'~$b64_amblem += '98RP9z9qELaoDErt/FdSGbjoqA8IY7qs0mPWtqCUKY2WabMBK5YGYySakNAg0dgU0wilkUaIVKuFb7SgX49oCEb4RKHeE0lsQqff4e1/8s5yD/oClRLBGIPLHe//wPs45qinMNudJUkSarWtxLg/rfGppChHijy3klNULshYokCgGhBFJl4YxpJkqCKZF8nKOj0O1FRLXr3WBm9e64S0ohSKm8KjeUnpRjNEU4+mnorCHTdPVn1exeBklDfmi2JH6ptgwXAzvo7GWnrDef78/X/O0ccczXA4REzF689zx9hYi1u+8x3+/mMfY6w5gfduRNAi9XtWi4mvUJdGWSN0UuH4xw856Qkp+YyG2aavsH0paJgKdfOJwtO0RC00rhJV6OCv2gJD0cv0R5Q/'
'~$b64_amblem += 'j/jOa7lWQeU+f/L2AznmFEPj0SouB0wqPaZkY5gKP0IWgsGQygBLk6W6R1SQmajwr53m9dTkerSe1Nghtfdp3Ucuak5bjTHuvPc2Dtj/AH73d58UkQlbskq8elqtFk9/+tP4p39cy2AQaBKVe1I9WKdee0nlN18PKChDcqW2qGREPliUKrlUt4avUQ/qOltfbATVkrpSPneNGFXSEERK2V/hdBEQLGp6iIq6XARd+YCWSDE4rcqfUYGi1v6eJJa53jRnvnANf/U3f0maZWUYygL1Oee85BwefOgBxppjYTpbFDbRns3U6//I95fYXBe3fJYrH35tlwOXO/IBGC9a/OAL7NtFasriSOcNV54HcYrm0PCiO9eT/M+76U8bfVOWM/WjAjvMI+2K1UEf'
'~$b64_amblem += '4J3klxgMTp1mDGnrJAmtEbZOVQyZGMDSZIesI2NAiwkSWqGB1oSEJlZqMGmkTpRs0lgKjdApAlwaeUU1V1SgnYzz9re9gw0bNtJuxIa4Zq84HA457PDDuPDjf08v7dVxnxFVnV+gq/DF0KwUh4QaOi+zshhpVtMaIpNpITSplT2MlD8UtGJf2yTVFLaUcY6c5gVztV73V6mOEijMMbe4pIBrfeglC2j0WrfNKQecoe6f57GHPI4LP/ExfETRqP3/We5oNRv83d99lBtuvJ7JsaXqnBuluOmiOqFc/IVtYmJgbginHN3nWYflZFOKraf7OdQHl/vRslsXqMBK3DqkQ5Kq/84WMRuz5HqXcX9cMP4nugEA1nEtgO6rR61Xyc/LNR/3kmmiicyYLSX/'
'~$b64_amblem += 'h+jzILV9KSJ4yckYspvuX94MNdlP1cyILtQF1aCzRX7QIwnyqkqj0WLnzDbWPbiBF5+9hix31YEtEgIeMscRRx5Owzb59ysvZ6w1gdfRPkbqojRqFuELjOtK/9KSZCdShxMrmkE8iUVGqdhVmmcBb0q9FqfM1oqDirr0VcqmudywPnp2VP1Lwe2RosTWCuKsmnvVR0ox8mqslTRLWb58KV/60mXsf8D+pGlWoj4I5LlnfKzFHXfcwctf9nLE29rvK3ZtUld/m1Gyw8hk2GCN4+Nv7LKX8fi0ILNJGRQkJSqwAFgvBjZZ7U8H3gvJtPDh2439Zid5l/r89uPBrvtpNkAYiq2xV/Dp+X3kiMMt9gmONE9IzDw76Zk5rJrRQIrazrck9GSWti5lBbvj'
'~$b64_amblem += 'yUZMtuos0zq/o7o6F2738DXMgmmi9552c4Lv3/EdVixfxXHHPZVhmmKNHXEMzvOcE595AtNTs1x7w9WMtyai8eri2YPKQq92qQ0ZpdR0jy7EmosCIvV/x1NeR2DIchPVh1JVtVVDarTut1TnhPnKIEVKEmRJiAyFg19EawgbSxeYVGrQn+LVidectWvXctwzns5gMAgmV7X8t8AC8Kw58yzuu/++CvYsGVyU5U9d62UKnUgscxsWpobCG07t8bKnpqQ7NaTAqNQxuJGrOpgEFy9SWPSaE7B/j5ILTfD3rSd5/708uD3L3gzkD/9/ssrMj3MpHWr/Yo9DxRsvOW0dqxkSVXV9vcUBoSFNNtnbyclo6QQNWjRo06AdkaEEq02sxpIolkahQS4mx5XY'
'~$b64_amblem += 'xpRJNabkFIHgnTLRWMY73vF2brrxW4yPtcldXk0JCYEKWZbx4Y/8NS9+8dnMdHeR2MZIA+hr+RBamxmMagoqf5zcq4TogQq7d0WzOiI4qYT6pbQQEYdKnZEav5YUoSwaTWaKErdiquoC3XPg8tTmGeoXbc44Cyj1ulWzG4ADg6pKf9jloosu4uRTTmIwGGJsUr6G3qvkuaPdavCe91zADTddz+TYMsrSR6ulLjqK+RuRGhwqJAYGqeWxe6b8jzMG+KlIBfOls215hY3WpqEsCh6OURaax42QaUADB+pv3CLywEDXGqEfDeB/+g2wlrUOkJvJrvOS32JJkpSBbzIe+f9SRadWUjUVMRpMEy05KQ+bH9JkCQ1tB8IcDRLaWJoBFqUR/q6N0Z5Aa6Q6'
'~$b64_amblem += 'iYiRyiiJLnaF1jTIh56Xv+yVbN26jWazQZa7mvFWgNmyLOczn/k0L3rRGmZ6u0iSho7MQLXGgGTBlJaFKrNosehHF3lesxmskdDEeRXvteJ0iYnhDoIxRsRYwUhZWoUNWYh6tByY+Yq7L6EEit9XGKxJodkr/p9yAeuonrv4e0g2cfSGHf7+oxfyspe/tDz567OePHdMjLflS1/+Mh/8wAeZaE/Wb9GqdotvNZ24ioqa6MwjGryZUud57yv6PKrlyTONUWjFqSOU12isgsp6zke9al4NvtQRvM1zIZ8iuWqbDKXZ+Ezxo///Dnj7//vgalYn67jC7cthmRg5I6XnhMR0ZRoneRGUoVJnE0iVA2Np0JFdNGizUn8nBGvHvDGp0STKjSSL4tpqMjoZ'
'~$b64_amblem += 'lZXWhmWK0mq02bpzA9//3g946UvPLt3mTBkYZVDvMcawZs2LePjh9Xz7OzfJeGtJcGSrUXa1dGEWCnfTogzTWuMQwkjCEMmXibYS0buiRJERhm4RBjfbm6ebDSTLMsnSlGGaMUhTOlkPVUhsQnjeOnmttMSSGmtTfOnDJ4uxfo0uHlT5jFoUetbg1TFIe1z4sY/xuj/4ffqDAcbYkcIwd44l42254447eeELX0iW5iXdoRK4mIrhE4Hx8uSXij/ftDA9EF70tB5ve8GAdFswKSub5uIWcBHW9DU33eKHcDKK88Yboenw311vkr96yFyyK80+WXN3/pFv8mMqIAH0AJ69bIUsu1twewjGbZd1Zka2YMUW6WG1l1kXtVeOnCf4U5nwK+jJLI4UR0pO'
'~$b64_amblem += 'Rs4w/jvH4fFkeMljNKsbfYgL6L14vDp8ObYK+mSbWGb7O/j917yeCz/5Ufr9FDGmcOCNsUqKtUKSJLz+D/4bH7vw75lsL68kdrH0ljruVhi9yIIZeCFle4SmskRatbRvLUlIgzzlA//7QzzusEPJszxQu+P8IrGGv/jgX3DNNdeyfGxJcFTQmt1pvW1RRpibvm65rap12LQU4Ya5n1hrGWYp3mdcdNFFvOKVL6c/GGIj1l8EWTjvaTYbzM1MywmrT+SOO+7QibFJvPMxxLw26V3s/1He04IRayDPhZXLMq563wx75jluGCyW692+ukJ/SZWB6keCCSLEJqUhgU+VZh99xzcNH1xnjzaSfd8HV0v3M98AAGtYY2/ky/3d5YBVVlrP8KS5x5m+zJbY'
'~$b64_amblem += 'fsUp0wVazyJbxjMjW9hXD0WiHDNAndQE8sVv1dQMU2Wx1WI9XUZG+a1ePWPNCW665TrEW5793GcyGKYV55CQXhKGXZ7TT38BRg1f/frXAp07SfDq60Gq1a2jIwaTUlPxlU73fsHG19FHeWpn3vHBv/xfHHPMMRx40EFy8CEHy8EHHywHHXSQHHDggVx/w/Xccut3GG+1a7fT6NaixtevQ5kjSKFUgqvaohabNOj2OyxZMsHnPvc5znrxmurkl8q/1nmPNQa848wzX8S3vvVNJseXBelj0YkVxBYpgeqK+BC9fkrKg0AndXzsjR2O2jsjnY1pP3XtudZSPeNvGaeVdH6ISF41R5oLmkFTcRu3SvLBB+Qrm4fur94N5tqfIK/jxzbBa1mrgGTa+XDK'
'~$b64_amblem += 'YEcmaWIQTWiVuH3R9FDDaSp5o5LQpM8cd5sbmWQlTcbKhrhlxmgyRsIYCU0SLAkNrDZLUU3VGyS1pjgI8Ev9cXw4p0y2V/Ke//lu/vbDf8eSiTbO5ZHEJzUFEwyHKe++4N189tJLsC1Lp9chSZKiQhYdIdCN2q3U0ZiI+KgyoqUtZKplCVQ8GrZBt9vFOSeDfp8sy0jTlH6vH8l9VchgXZKo1Kka+iPmGMWdGGw1quluANMbjQad3jT77/8Yrrrqa5z2gufT6w8wJvh3Ft9wQHaEdqvBq191Llde+TUmx5fj8jxAzHHhFyMto1WpY2o3ZlHBNgzsGgivP3XI848aMtwW4q1qHJXagtRSuyGlYRYl20/jwi9uABe8f8wXN4i7Zc68T4ALfnx185Nt'
'~$b64_amblem += 'AMCvZrW9k2u3DrXzScUbRV2L8crzB6nx+WvvK18OpSXjbJcHeMh8mxXsFTfAOA0dp8kYTVo0aIVhWRyUWV24AeyizTBivqWmLJiXNB/FW97yVj5x4adkycSYuNzhvS7IIRP6/QFnn3M23/jGlTz20EOY6e7CWhtgwdFMihFhTdGQqpY0DKkxK9WP4P9FU1rLoRNThkJba0mSBGstxhipw65a0ymM3CgyOr2tBD8Sm2BGEB9jLQjMdad57nNP4vrrr+PoY46m1x9ibVJrjoklGYy3m5x33u/zj//0WZaMLSPP8/Cb1jrMWT/sapRnldJhsGFgdiAcd0if95zdI9+iWBNiYQPHXwqoaoRqM7LDXeG9FJGFCIFqBg3F7Zg29sqdXAn5N33U1v+iNgDX'
'~$b64_amblem += 'cq0HpK/zf5tqdwf4JNGm1iu8Ut0l5ZC6ssKKts1tmeABuYXN5i6WszcNaUZEqEWTNo3iZpAmiSSYAhoteESFyGZkchynxFqDSn3YDOPNCX7/D17H334k3ATeuzKQTbVIE7F0ewOOPuZobrzxel7z6vOY7U0xTFOSJKmJabQ0AtA4Aixc6MoTvtwQNRqyLxZ+hcDkvvBYqoZrXiseplet0RNkdPMteugIwuOrjqMsLZJGg26/S5YNedefvYsrrriCvffZOy5+Q0SnIsEtx1hDu93k3HNfw6c+9QmWjC3Du7wscEa0Y1rriXQB1ydOe/PcsPsyx9+/ecDYfB4GXqXTc0FpDn/X+hVbktwETYMFZbA6pCBH4TzYDLl2C3y/I38BcNZPePr/xBsA8GtY'
'~$b64_amblem += 'Y9Zz65ZM8r/WUNg7oxaPZ4msxNKKlWYgFpsCDdKqhFZVGrT5oXyVabOBpbo7DZo0mSBhPG6CNg1t0dQWjUiiK2+EuAkKjXEJl5IgESotGKSoYrAsaS7VN735jfrn7/8gE+PtcJg4X+HiGtwOur0Bk0uX8smLPsEll1zCyj0exUx3KjTRxuDLOromGB9RkUkJU/ugIxBfuznCx8NmyJ2rZhT1YOmi7TMycqr/qMeiWyEy/zUWYMZavHrmezM8/vDD+NrXvsJ7/+d7yXJHr59irInEv/CF8jyn0WjQSAyveNnLufjii4qaPw69CyK7LEgQLcjc8TOCw0dgqauQO89H39DlwCUp6Vys+33dx3O0USoC4iV6AJGBDMOJHzD/+HCQKPn0NMkVW/QL64bu'
'~$b64_amblem += 'GgWz9ic8/X+aDVBohmWX71w4pLcNcUksdREVDuJJpDqM7hGlYLlMT5aaH7zVhFv4V3oyyyR7xE0wTlLrDWwshxrajIzSZq30KeSWtfJopPQKQnx1IGqZbD6Kd/7ZO3jLm97KkrEmjUZCnucjOmFjLcMsp98f8tKXvpSbb/4W5557Hr1Bl7n+fCxPpF5yRD++6IygvvQrKoZmikrBMtXahmGE0lHVvwuTdCrocxS71xLxUUJVF++WgmRoLGINnd4Mxgrv/NN3ctM3b+LEZ55Itzco09291zLlM81yxsbHGPS6nPl7v8ell16ik+PL1OWu3tNpxeKXUZmLjopdjAgNa5gdKu99VcpzHt9nuNljDXF6N+qyX9n6xeu0wPddNAbOa5Z+uaA55LlqMsR+'
'~$b64_amblem += 'bR3dL2zzbxd+iqP/p90A4VtdY+a4cyon/4sQ/iO+QZudbGA3eTSHcixd5jAkMb9KykFU5TCnGBK8OG42/0zGgHFWxdZ3LNCoaZPQIqEVB2bJ6E0gNqA2kmCiE0VJpFNbmvOakCmEqrK0vZIP/+1fc9aLzibt95mcGCNNs8rhQiu5Tqc7YK999uFTn/oEV171VY4/7jjmejN0+z1sYoMetqiuy/8EAl3VdNZoDjrKKxITeowRQkLdGlVHoeRFtX/piFaO7qRwaDbW0h3M0e3Pc9ppp3HDjdfxvve/j/bYGN3eMFAb4rygqLmHacayyTHWPfwQz3rWs7jssst0cnwZLnc1EWnlzLlQrwFmlApBSIya6sPrTnb8t+f3SDf6QHXwBTylxfBi1MCpWOiF'
'~$b64_amblem += 'EH5ICHVwYeqrWSC8uVwwufitu7Bf285H5uD+z6358bj/z7MBINwCZpN3f5cxvNWQNFXVtRjjNn8jz9LzmGQVuWblTSALplcBZfc0tMmQLjeaSwBlCbvRoFUrh8Zp0A7IUO0WKP5tNdwCtmSOVp5DoUSq2KWowefKsrHdWPuFz3HiCc/kjjvuYvnScfI8x8Ua2PvQPBprGPSHdHsDTnzmiXzjmm/wmc9cwhOeeKTMdqdltjcfpp3WSpFFW8S8+YVQJKObIPQFPkw9K42clvDUgjNn9Dko+4gocBFEpBD8dPtzdPtzPP1px3HF5V/msssu40lPehLd3oAsd6WHZ7HpnffkuWP50nGuueYaTjzhBG699VadHF9Onucy0tSWmrz66Hek+ysN8lsJ7OwJ'
'~$b64_amblem += 'px6d8cFzZ8nWDUPm0AIoS/yCCW/NxKlgd9IrdJ7gMykZn97hbSr2+i08dNFO/YCejzlr7U8fU/xTbgAU1gjcmarXdxSE2hbjbJP7Wa93cS7/mwGDmsH1iBdGOf1VPA3aDJjjRvtpwLOElSQktCIs2mAsIkTjJYeougkqSnVwoHgkdMiMuNTlmWP52Cq++73vc8LxJ/KFf/5Xlk2OY60hiyVR1SCH2r/THTDMcl72spdy4zdv5NJLL+X4ZxxHb9BjrjdDmqZirMUkNsSNxGmxLnZ5r2BK1UX0lIJBuXikpiODt+JfBXqUZTmd3ixpNuCZz3wmX/jnL3Dtdddwyqmn0oubWIwdDYyIAYONZpNlk2N8+MMf4eSTTmHzxi26ZHwpeZ4tym+IMz8xNaAz'
'~$b64_amblem += 'giBa7waaVpjtGZ5+cMYn/rAD21J0GJOlvQSJo6vx0Qs2X932sPhYt7Cbr07+4pEIum4X5vrtcj4wv/aCxYL3/4gNAKx1sMZu4e4rc3WXGEkaHpePMcn1cgn76ZG8WP6MeaYxakcPtapMjdewo0Gbed3FdeYiHCkTrCLRJC78CZpM0Cp7g1bgDKmt7FdKQl2NM1QwhrTuQBezu3LH0rHldGb7nLXmJbz5jW8hG/ZZtmSMLM9LL/vSf9QEHtFct4+K4ZxzzuHqa67h69dcyatffS6r9ljFfH+W+d4sw+EQBKwNkKaIKTNrwwnuq0BxqU2coiBdF1OvS+GmMUZt0lBrLVmelaf9ylUrOPfV53L1Nd/g61//Or935u+R5p5OdxClPgYtAkU0nPpZnrN8'
'~$b64_amblem += 'cpzZ6Z285CUv4S1veTOCpd0ak3jyizyilJ1R9lccNkv8kRoW5vrCEb/juPTdPZYOBrguGNFwA9RYe6KUjtKSx1rfg0SlDwOgH/uA2PAWp78qzvVofGOLXvO3u/ylnwd71k/R+NbfEn6mtzAcE5V3ec1PQ3SyoU0/z7S5Uj/Dy+WdTMlmvsqFLGUlLiQc1wBeqZjq4mjSpiczXGcu5hn+VSxhd7rswtbmCdRmzgGQG8af2FSlglb2YfWyslBDFM/jMkcjadJMmnzk/3yYa6+9jr/5yN9wwgnH0xvmpGlKEmvlQo9WBN/Nd/pYa1m9ejWrV69my9atXP2Nb3DFFf/ODdffyIb1G/DkBQBJYpMwXNMFuqYRn7N4wC6Y+ZbNsPf0h93ytVu1ajee+tRj'
'~$b64_amblem += 'Of300zn5lJPYZ+99AOj1U5x3kQ5uRmcDqmTOMdZuM9k0/NsXv8hb//CPeOihB5gYWxpCzb2vQZ0Lc7sW+/tUYjmhaYX5Puy3R86l7+qyKu8z3BEXWIQ3y5NdIi07r+wMAwco/g5zCY7AkQZbDOi8B+fQhsfcuom5G3bo6wT8HT/TQf5zbQA8rLFbWbtudw5+u8V+DHzapG1uNV/iKF3Ny3gvM2Yn3/JrWcZu5SYo+DEjwx48Dcbo0+Fa8ymO9WezjL3osOMRyElSZhib6LRf1crVwvEarPaKhRf+7surWyMCsmxsFbfddgcnPftk3vCm/847/vQdrFr1KOa7w7CYbKBs+EjXN9agqsx1+qCwctWenHPOOZxzzjns2rWL2267nVtuuYXv3vpd7rnn'
'~$b64_amblem += 'XjZv2sTsbKfcSoWWtcg2qOCyShw0CpEq7bExeeKTnsAxTz6a449fzbHHHsujH71vrOMJp3306TcmqUqsSAbKc4dNElYsHWfjpk28611/xj9c/A8YEpaMLQ3OGiPHTPSDXVgGxe2xwNyEViJ0+sL+u3s+f8GQR7d7DDeBLYYmXkvKvBbktYXvq0cfzcfmt4hCRvFOyHPFIH5+Xho/2O7f/Zl57v15Tv+fhAz345hCFta6PcxBV1ppPBuVrKsd+3R7Jmf4P2LCLOUjnMf3/NdYLivJSBkNy1xo9ig4yRCFp+iL2YtDmWUzmQ5IGZDHR8aQXIbhz0iqc2TkpHhyXJCv48XhIpEuoPNVxkH5PnwUfSiddJqDDjiEP3vXn3L2S19Ks2GZ6wzwGlikUop4'
'~$b64_amblem += 'dGTW5JzHCLRaLZqN6jDqDwbMzsxw+x138JI1ZzM7O0uj0SDLM7717ZvkqKOOIk3TcpM552g0m7zm3HP1oosvZtnkCmbnpzn1lOdx+RVfrrEzYTgc4L3GbC5ZlBmtKC4PDs1LJ1p0en3+4aJP8cEPfJBNmzcx3loSHA99ya8rK7MSvasb2hbITz3cRKGdGOb6wiF7w+ffm7Lf2AzDTR5bmNoWwda+EkwFlEcWDDUklEQDgdmwaXwWLE68B58rzuOamMY1D3Pd8+70J35+DRIbX/1ZV7D5+TZAKIXw9rUedqpgmtLy39dv8LDcTuoy3qyf4gnyLGZ0O8FmpU50qycFh/g7SwOAG+UzPCS3spS9aTJBm3FaMhHoE7WeINFGHJg1I2waxDam3iAXk+MC'
'~$b64_amblem += 'Ii0hPBNvg8C4XD62knUPrudVr34lzz7xRK644gomxtssnxwPPkBxgDVCwRPB2tAwD9OU2fk+s/N95jp9vAp77rknRxz5BNRU/PsRCSmjUstH/CVFyHRmrstsp09/MEAx0aVBShFP8TyhoVeWLx2j3Ur43Oc/z/FPfzpvfOMb2bZ1B5PjS8ML7keEc1rldC1AeerJWIU9uEIzEab78PjHKP/ygZT9JmYYbvYkLtIcXFzoThAnpXhlxJq6rt7JgLmg8PEu5js7cDlkuajxmPt3MX/XdBJKn7Xoz7P4fwEbAA9rzDbueRjlrSjWYn1PZ/gW/8o8U8z5Od6iF3EkJzHDdhIaC2IuR4wSUXVqCLYqt8g/8wP5MpOsYowVYUIsYU7Q0LFqcky7dK6ruESV'
'~$b64_amblem += '/YqtqcxEQ7K7jJDqwume5552a4yl7ZXccOO3OO15Z3DqSSdz2Ze+TDMxLF86TtJokGcO71xku9Ws1AglUoHQeK90+znTM/Nh2GbsgkjYimmqNbhYH+GiLruKuNl0gapLvZJlOcZaViwdp9Vs8MXLvshznvVMXvLiF/O97/+AibGlNJtN8txRhkHXyQu1DN6R019GbM4wijatMNVXnv5Y5d/eP2TfxgzDzYpNBV2Q0ChlAFkha4sUByc1UYvCDPhhxPkzxeXhtnMuFI6dvth1M7z5f2xJ7/7cGuwF/PSw5y96A0RUiGSrv+szHvdviDTbjOe3cw13yA0M6LJLZ3grn+Zp5oXMsJNwysuoykEXWHSI0mKC+8yN3Gg+g5eMCVbGgVkrDMu0YJK2IpO0'
'~$b64_amblem += 'USnMyk1gKy6RVBbtaF2qXblVqw8lzWR7kon2JF+76ipOf8HpnLj6eD75yU8xO72LFcvGWTY5Fq0YHblzkY9TcqfDiMqH9yVJQsM2MYWr9sIlLiPkZtXarVANEiNM7ivxiPc+TLSBiSVtViwdpzs/y0UXXcwzT1jNGaefwXXXXcfE2CTj7Ym4aXWRU6fU6d+VV19R+mjd48+AJAmyY+B54VOEf3nfgFVuhuFWTzKIGIQLgSFl6NpIYmHNxcGHya560BnwvdgfpeDjBvDh43nipHHfNJe84B5/8dWrSc5a+7PX/b+IJvgRbgKk7+1rxow7LJHGITmD/Br+wezLwSxhN+a0yx/KRSy1f8K/u4+znFVRFO6LJbAo+1JxtHScLXI3s2zhKbKG5X4fptla'
'~$b64_amblem += 'T6GvolfrmFF9XC9SO/FGw1k1GoYVC6NoSZ0LWqyl7eWoer598618++Zv8ZhH78/znn8qLzprDUcfcwwrlo3jgV4/J8+z+DyFzaGSiNJsWGzSYPTeG8VUiqDMOj9Ia64VCSE1M8sL756E8YkxGgaGmeOWb9/MP69dy7/8y7/w0EMhC3q8PQkSNrTUpRVSSitqWh0ZIbOZH3FaGhF29pXff47w4Tf0YLpDOg1Jf1S8Xi32IvEzQKEL/WdUBJ0HPxOuFu8EdarOIXmo/11TaD44xQ9v36Kv1/MxXPCLWfy/6A1g57hzaok5/NWe/OqmjpltPKA3yVo5Vd/AkHm2ZJ7X2L9kqezO5/UDLGESg8WFC75s4bTWGngcTcbpS5druIjHm2dxoH8aXaboMweM'
'~$b64_amblem += 'lfU8I4hFVVo5lRGnglCMVj6fpm4MVRpRmgg4OxBlSWsJxgibN2zjo3//d3z87z/J4UccxrOe/SxOOfVkjnzCE9l9t5WhSQWGQ8iyAcYIqI9MVEdiY4ZySLkphSp1WZksoEQUST3j42M0WxYbIc+7br+Nr371q/zbv/4b3/nOd0izIUYaLBlfGrB/5yl9yLQmLy33uVRSxNjcmlFslkL02rBCmkLmHH/xqiZvedE8+Y4uvmOw3RpnvFbjS823R6KpLQUFInr96AD8zqCpjimb6rzgctXcq1qQrTPSv28ueeUbdmSd/34BRn7Ouv8/YgMQ93yyOb/jpj3NIX+I8HctxtNb5SvJgXIUj/VPp6/zrMuHrJG3safdl4/zJ3gy2oyRk9UMPSp2GKricVgS'
'~$b64_amblem += 'VDzf4wp2mHU83j+bSVbSZWb0Sg+mq2RRpFkL4hz9tzi85gUAsWByUL+IwiBJJeSKtVotxkwb7z233XYnP7jte/zNX3+Y/R6zH0c84fEc8+SjOfIJT+KAAw9kn733YqzZZumypeT5MCisaloEKlR8lMH8I5rgTRsf5rbbbuf666/j+muv484776LX7wJCuznOkvHg3+lcscG1huhU4NuCPNGA5FdO9wsbX5qJMN9Tlo8rH32r5bTj5ki39JC+YOcqOkOp1HLh6+oC8yqpCxsAdYZ8B7jclyIl7xXng3TSgE8HNDfM6Hln3Zd9X9dgZe0v7vT/RW+A4vBLtvp7P7q7PeToRJJXD7WfXikXJcvZmxXsA2LYoBs5zr+UfZKD+Sv/OrboAyzjUerJo89B'
'~$b64_amblem += 'daLUkH0EGJNJNsld7JL1HOFPYi99HD1moldGu4TrtLzrK5Wa1Zp2taijcSFxROo8+kLo6KtypqSABqlgEIyMY8wE3ns2rN/Ig+vu44uX/StgWLlsFfvsuw/7PnpvJpdN0u/3y0A5XUCFKG6rUppfWN94TyNpcet3vsuxxz6VB+57gJ1Tu8pN2mqMhdPea+T15AsLqzLBpXxB481WeUNWZgTlaE4UMBgDiRh29ZRj9xc+9jbh0H1mGW5OsZkgU3FQVVyqTkp8v+hVQkMcKBAjiI9AvkPJB5VoSL3gvEge0vsyUmk9OMWHnnMfn756NYmsjVjAr/AGKG4Cs9Qd8PqOefCwNuNP2a4PZV+Xi+3pvAWrSxFpsFE3snv2RN5vv8InzFu5Uf9VJlmOxeLJ'
'~$b64_amblem += 'F99xUpVELcZxknGL/QL7+EM51J9QDs7SetyDVsOkilNjRgQjGodkqC/d16Syka1kSrJY7K/e46KRbrPZpG1aZSXX6/e58467+OEd3wOgmYxhbVJBnn5UEDOSpVLz4Uxsolu3bmXT5g3SsC0m2hOIMep9aLzzPF/gkREr+8J1T+qExMjCLE8I0dH2t+oBGlbIc5jKcs57zjj/6w2O8XwHwx2eJBPYHrx4Sr/XUeu78t/lLMBVjg8iQr4TXDfKSV20ifTFkJC8qdK6b4bLn3GPvu0/4uT/BaJAj0SYg/v5yrDpW+c4/Ja2TDTukhv8LXI5Kp6MHuDYxVYy1+aPuZQ/kL/EAV3msJpQE5YtojcoYXLZZIxN9i6ut59mnXyPCVnGBMsxEQ5tFvCoJpVT'
'~$b64_amblem += 'dTBuDxCpJsG0vcw0G+UPLc4xq0K+JUa9VjQfxTmPcy5QCozQajeZaC9lor10gbnsgoKnZJQ+IhmIRtJgvLVErbU4deryvPLQqURHqjXf23ofEY0Xq4QGaub6sWk3NZ5P0wpzfUc7gU++dYK/+5MB7d520nlPkpu4+CnT29Uv0G2WfP5C4SVVaYTgZiCfK0K5Y8njBOcgV1wDaT40w913zOkrVBF+zmHXL3sDlE3xem57MDFyBqrdlo7JDfI5f5tch9ecTPtYlCEdNmfbOcm9ng/oV3gsT2ZKtqN4rCY1WnFdJli8zp6mjuEk54f23/mm+RyzZjuT7MY4K6Ixb4uGtMOjhElDZoGVBYJ7DVqDKtbVRKGNlIKbUfSp4LZXTXYhvPc+wKDO+Vgyjfga'
'~$b64_amblem += '15miNfR9tAuuj0uCW0VBGhqNt6snrZSqsvp3qQv8NWI9Fy1NRGK8YiOwu9nZyzn+8HGu/MgSXn7yNOnWKbwDOxDYomhKEaFD6cZV+DnGLFYtWJ4F0S0iTG4W8pmIkLrA6/dOcU7JQiXa2DArmx7u6Gmv3chU4WbzH7RO/8M2QCyFVicb8ztvFsx5lsR6zfUqPqYbzJ0iQM4QyFHJ2KCbWe4O5j16GefJh0CazDIVF6h5xIsmZJOFGqTFEmZkGzebf+E2+xW8pEyyG01dUhuWtYOWoKBV+2pDhFugUJqFoVkR+So1wUc5KNKRc1QWZI+xMPMeZVGAd/lzqP4ohko05UJG3bij2zIiC1tnWSwpLwJwKmRHqHVKghFomnDqe+d5/yuXccVfCoftvoXh'
'~$b64_amblem += '5h7WCtIBNgFp9G8sWJv1TVBEFxWbIE6CJXoW5x0Y7gq5Bi4u/jwH5wWneOvVbJ9l+p4pf9pZD3D/58HKL2DY9Z+1AYBrcyDZ7O/4J/B/1GKs0WXGf9180nfsDlBPqn0cKRaYkym2uzlO8W/mQ1zFCWYNXTr0tRuzxswjMOXD0KxAihrSZIvcx01mLXeZG8gYMq4raDNeagmSkjrRqLxJR5wn4tRYanoCNeXEuB7cUZ9DjGTZ1tzsZHTgvQjt0UeuIkekk0WpIrL4/5MFAHC9oa289GURtcFIoDDnzrOjn/HUw8b42kdW8LZXzsPsZrL5nKRtYEpgfQ3bj1FE9UwuzaRib8ZyqGx8RfBdId0ZTR3y+Ig5aVkMa56eFzZM60vPWcf3rl5N8vOQ3H5F'
'~$b64_amblem += 'NkCFDG32d/6VI337mCxpbPL3ui/JR+jKLODJdYhjiKjiJWOT38C425c/4tOcb7/AwebJzDLFgF6pANMRz4QRShEN2ogIm8ztfN9ewf1yC6lmTLCcMZmkQSMUQRIUZiVVQm0R6Bf9juyoC4WamgeSlN4XC/VR1BbbIpOGRzjrVX4CpmJNPVBP8pWFG4bRhCJq2pz68yUmeJLO9B1LW5a/+W+7ceVHLEc/ZhPplhlQg2kIbAM2aRxk1U78wpFZo6NDuSEqvx6NU2DXEQbbo6Gvqx6ZF7LoNjDTE+6f03NesI5/v3o1yYnX/uIRn0d6s/xy3hRIOrrz+nFWrmzK2NO2+AfTjpmyB/IkRGxZ44sEps6QAbN+nj31cTxTXsLvyGPZyjq2cD9eHU1pY+JG'
'~$b64_amblem += 'eKQvpwRvUhFl1mxnuzxMn3majDHOchrSjJ/nSy+dKsyvcqCTkcZRRxzrZAQ/lAVrdfRzymiiSFz7/deex5577YmPGbuFnsFay5e/9CW++93v0mwUuVzVeV7ZaFYlzKIYUqk8+o2EEqf49sKpL9IZeMly5ZxnreD/vncZJz11F7pjF67nsTaWepsE3eKrpt9VrM1AJ6kw/1r8TVkKCZB1oL+tln/mQoJl7tDco0ZhboBZN5BXnn6v/uMvc/H/R8GgP2oDOMBu1bvftBeHL5tkxStu12vSllmSPEtfScM3UfFYGoHpGB2yd/hN4C1HchpPNM/jVvkyX5ULuYdbQDxjTGI1idBprQaJ2uNg1d5CUXbIOnbqBiZ1N1bpPkywlBbjGBmWKI8jL82eRFy0'
'~$b64_amblem += 'M3Hl0xoN3qSGkJ1c2sTXw6Wr0epIQmWJbPkRMfwCOLSaE0mJEBXfT2nhqxV9pCqxpJYmgFaCFaI2wlphMPQy63OOPWicC/5gBc85tg+zDzHc4LAiiA13tj4ETDukUav1tcbZL9ikimpec7eIJZKgZB2hvz3Yx6sIThXvRHOnOBUvgukMxD7c8a867T699DtH0Tj62ko99Zu0AahePjVb9LZX7W2PyMZ06Wu+q5en1khyor4KGxB4sdhQbZe1gWMnG2j4Nk+WM3iaOY3vm+u4Sj/NbfINurKDho7Tol0ufK31TsUqaWgLBOZlB/Nsp6FtJnUlS1lFW4M1Y9AYDMjxJWZd21O1Z/WVI4JGH2ddAHOqjqjKKL1T66+Kjmh164Owahi+mEWk1HMYYTRv'
'~$b64_amblem += 'tSq/jCA2EYapZ2aYc+geY/zhWUt55fM9zeYm8i0D8EIiMRutK/AQ0PGIlVDf+8rcrM7rj8Q30bwG3TqJJ7+hu1OrSyFQm9V7JQ+LP5kf4DZ0/MtPu59Lrl5N8ste/L/sDVAvVmWz47y95Yj2mEy+9BZ/eapikxP1FRhshEBlJJ8uEQNkbOVhxBsO8MfwRo5jq9zLN+WLfFu+zGbuRPElQzRYnfsKQo3TXkvIsnWSMSWbmGErbSaY0GWM+aXRgMtGkU0Qy5tC0CyVt4+h2GxFO+VL+gRS5qmgIhSZR5G8LAW9QYwgxmCNKRe+c77OjZKaHVGNqRnMtHSk5KpoFtaAFZFB6pkdOvZb0eBdZ6zitS9MWLFsJ35qlmwmlEjhIlOYAllPcGGL/j2olO4N'
'~$b64_amblem += 'lXEVI6EVQd9bmJHBYE7o7dIqMkrBB4IbPhRIzfmB6a3ryzmn3++++Msue35kn/VL/rpyPufzSfuvnzJqXtVnPvtdOd2s1rOlocHRrGw+RwQ0PpqoZ6goEzrJpKxgSJ975Wa+K1dwFzewQzagkpFomAUYSYL4UrXaFBoXAATrdQ0phw1t0WYJLR3HYqOLXLBjd4XiLNrdeqnCVsMz+7j4y/eVjLNovqK5yzn08MNk2bKlpFnQHyc2CSa+eO695z5mp2dJkkTrydX1ikmQ+P0q9ZBLKyJGYJAqfefZ/1FNXnPaOK95vmH3PbowPUs6CN6cJcaiwMaA8Y9cdYXMrMpeou78K5WvZ9k2DaaF3kxc/D5QHJwXnAs8twSau3oyt35eX3jmer5x4VE0Xnfr'
'~$b64_amblem += 'L//k/8/eACO4xqPliR9S9I/70smPlBPlaf6lMqETCB4jjbJs0NINzZcLKkggMxIa0Xm6RVemWSe3cZfcwL3cwjZ5mD6zseuvYM8Kyhwds2mZwCVxRtCgEecHBbemNEgMxpax9vfRzjwMZePnSd2hP6YT6yDri/4IiDuRBs1Gs1ZXSDnwqpc3BQhsEBIbBnDdgSdDOWzPJuc9f5yXnSKs2m0eZudJ+yGXN3huari0UkHvB5kKYUJS8+VZFJ1ZcHw8j6Dlhe4uYTCveAmL3hPkjHmGZl7ztkhrW497HprTs8/ZzPeuhuRE/nNO/l+FDVCHsP3e5sh3C1wwpOMOlqN0tX+ZWaKPxspwQSoE1YIrXJQkaAeyGLlhSZiU0OBm2mNatrGeO3lIfsBmuY8p'
'~$b64_amblem += 'NtORGZxkZdJlZbMu8eaJo6IiAUCkjGiyEpVlWvUDFfzvy05UyhTIeFvU4qqDcWYZWFEsc5FCNFOZ5+qoRUksgVQxJtT4aa50MqWNctxh47zs1CWc8YycZcvnYK5TLvx60opaAr5/L2hPkYRRja4boVBFS5MYQ+3iUxW3QgbzO6HfC5vcOdSr4A3iHOq85g0nrU0dbrpnTn/vtdvZ9quw+H8VNkD8HtYYWOsebZ7wOiN8tKcdc5jdJztJzrCD9GkYHC3J8BRJ5b6WbB6pylHk7olliqS4SHdu0GSMCRIa5JLRY4YZtoX6X7Yyo9uZlR30mCOTARlZTKXJIhe/oDroyHCs0BkHJZotpYPF91Ak26jEhBst3T6DmXpc5FprjqVG1C8pclrwe1SMCNZI'
'~$b64_amblem += 'kFsOw2m/x3jCqU9t84pTW5zwhBxMFz/TIUvBJjUDlrpHzHqBdVq9r/Y5Wo8fopZP6qpFrzEeLB9AZ6eQDuNA0oN3os5D7vEYNQ0Vu67D5Vfcq2f/L5j/eZ0cftM2QHxbncC1+X72d09Ssv/b1+HuB7ez9CXtpybd2Rez3e3DcjMX63gT9WJFSeFQyeMZ6+OfLi7EEMOUkeEkR9UHOpxE+oMIqnl0nUjxkpJLRiYDBnTJGOLx5NGJwsfnzTULiJEOSWVILilpdKwISFJeQrMqpZ902QfoAmcMLSe9o6OxIlmlUIH0h8pQPeMYjjqkzZrVTU47Xtlv3yGkXdxchsvBmKpZLoAETQhua3cIOl2VPDVVapnkMWJgFX2+tcjmivuhPy90pqNrgwZSm6rg'
'~$b64_amblem += 'cjT3OCM0exnpzp68/9kP+vcB/nwwF/wH0xt+TTdAiUrlj+HwQ9Xyua43R+zTnk3fsaJpTfdMuXn2FBIajJsuTiNpOt4AWp628fTVkCnmNY+Na/h4yCYLi9yTkesg5pQFG5UiY6X4uIrDiYsLe4DDxUIri5YsadkYh1wzX95Dio+5ZlrvL9QvoPdV4+KyoRVjFCOBITlIlQyliXDovg1OPrbF6U83PPmxObbZhc6AtB9ZnbbSJYsUp36UgG0SuC+6LTeqRMay1qr5ddbTPEqZXqHictCZUnpdKbOOnYuEUK+aO/Im0trRZ9fWvr7kjPVcpQsSp/5rA/yYm+B3OGJFYrmw45M1TdPPP7TPRp4++Vhz5aaXcM/ME8mBJj0SyXEiePVlkJ7TYsGHP8sF'
'~$b64_amblem += 'Knn8WIYvPITE4UcWckbKAMcwBva5uG2GMbwvuNnl5HjNw5/iUHU4ycsbwosrbyKN6QKh2veqVb5LmBQEq21M1KpkOdLPwzYZF+Gx+xpWP0l4/lMsxx6eMDE5hG4H1wkxrdGjt5oLS20w1SB47dwlsFmJIZ3RnHeBP13B568HU/vqQhJRsr4wPwVpGtDegPREcpvDgUrDS7Kpzw3r5vV1L9/KnbHed/yKLf5f0Q1QUjQcwEHJ49/d9+Y9Xd+SN+y7Ln3nAduTbbNH8NVNz+be6aMYulVY+jSkj8YyJ1eNC7849eMtIFm8KVIcQ3LNcOLQ8uN5WdZ4Urw4cpw6ySSYb4WU5mqhu3KjVWmW9cVfbYDq1C8SgMOC8qpkDoZ5URQre0zAEw80PPMJlhOe'
'~$b64_amblem += 'mHPkfp72RA4DBz1PmkWXOiMlvbNOx5D4CirARuA+oKeQyOgCr0/aVGrITzz5I/Wh2FD9eejMhE2HkUBvIJ7+jsxCaz5DpwZ84DkP6vlA/qtU7/86bYARhOgg+/jnOPzHdrj2AU+f7Geffvx9Zo/xXDbN7c3t00/ne9ufxIa5vRnSRhhi6SOSolJU4vFWkAwlK6HTsKjj4pU8ljRDHBlOM7x4MjLNw00gldtcXi50p64sv3yERV1khqn4sqguOxOvpLln6MP2EDyPasNB+yhPfSwcd7hw9MHwmFUK1sEgx/eV3EVPEkOl8lqQUSSAGkGawKygtyu6TZEkTu3ciIhmZDxZ2q3UB10RKc1TmJuBQT8ouKJxsMZQcI+iiae5tc+92wb6hjM3cKUA7/4V'
'~$b64_amblem += 'q/d/3TZAfAv2iwdw5O5Jkn90Nh8/c4+G8OcHPZw9b48dlhb0nWFjZz/unDqUu3Y9jo1zezObNaJBQYqQYhiApKikoRSKi9dLOP1zzWIZlJX2io6MjFyd5FI0sk6yaL3oI7rjR/oPRcnVk/qczHlSH5CaHEeCZ7Lh2X2Z54A9laMO8BxziPD4/ZTfWelJmjF2vufJs9rE2YZx8KhxT5T3FvNiA7SAIXC/oPcpkinaqNGSyoa4GGcXE9zClKbKZDLRbrE7B52ZQF0Ow96A8Hiv6sBZpJU62Nrn09fv0LdeMMfUr3LJ82u4AapNAPD41mFvnE3Ne/vaXH7unluydz92l5lopwHuSMJPtCtbwbr5PVk3vQcPz+3Gls4ydvYmmE4tXSCngE1zIA21PimQ'
'~$b64_amblem += 'Bk/RWPW7WPa4uNgdjlzzgCjFRe3KFjvcBBZPS3LaYxkrJnL2XO7Zd3flsL0zDtpTOWAPeMxKx9JxA4mLwc+KTyGLp7wx9XTuOAAzOjoOLt4vCs2YSbBJkNtBZxSaGksXGaFcS/3E95WBbp2TbQTSAczNwqBfFm4xBFDUOZyq2gZitw+4Z8dQ33X6etYC/KqXPL+mG2C0JDqmuf8hM3nytzt887lHLhny/gO2psft00lSDCrQavmwGUyohR3CTLaEHYNJdvXH2DkcZ3tvjF3DFp2B0Mks86nSzxyZKqlXBs6R+gxvQhmj4sBmWJthTc7EmKPdypgcc0wu8+w2kbNqqWfPpTl7rIDdVyirxnMmGxp0TeLDYs9CrZ3HNJrCbs1aqRZ8ZE+WIt3iCJcK'
'~$b64_amblem += '3VEFmnG17hS4R9FttQ7qkX65JeCklbLN1w24gjFVdx4682FDYgp0B5yqx6NWaUyl+JlM/vKbs/q+C6aYi9WSyq/Bqf/rugFGUCIBDm895g92DlvnWxp7vu4x0+6PD93h22OZTXODN4KxGh4NxSTxhmjGPxOoOzR6hdwYciM4hBzBF2WH8YgFmyhJAk3xNExEVBKJCzyurppohMh9j967iI0PI2UtXzzKEiWmTahIVeLUF7ABaUY9fpzksilOqxsVVFk3iy81CcUxPkKfi0Q/FXpdmJ+HLFO8SIXvq6iCs9BMc9g+0Ku2Dzj/7M3c9Ot46v+ab4BwSxfn2ZpH7bvPnZ32u3ekY+cduSQ3b3vcxuzZ+88LgklVsDacqr5YdDY0hGpAkrggo+OrtbGp'
'~$b64_amblem += 'jDfHiFyoWLA2clxctWC1+Pxi+FSUJzWRT4BtqAfqBh5DieTUZr+lIYWW7j1IoCsUC18fANmioWdoVAtcFinQtIggiO2olgwjG9NrBgOYm4N+YEZHq3ZV5wPdDaRpgZ0pd04NzPmnrXf/HH8KC3Wy039tgP80uHT1kr2Oe6g//r7cJatP32eedxy5K3v0qqGQY4ZesA2NCyuWGjY0l0WpVJDqtdwo9Wy/sCnESNg4tUUsNrgIYeMQqrAd0sqOqhTgyuINQIHs1CgRJRM8Oq9II5Y8OwR9QGF7/KkbNT1NET9USMaKOqlwaNOqjCqcZoY5zHWgN1B8/LyiwVUlF6GVKGxPZeN8Ln991UP+wr+ErlbjBv9rvn5+7TdA8TMYwCUCR4/v+9L13fY7dmtw'
'~$b64_amblem += '+KsPmeI1h8xkS5Z68Q6TIxhTLWbiDYCJJ5+AGo1wo1ST2mKRxolqmfoqihgJtv8JqF3g4CE1w1NTNbRSD9EztcVOpXCRJJRXfqDIdoF1oDui80+jHq+rFSuzRq0Y6XpL3D8oZIZDZa4jdPqQBw6/+hBb5H240BoNhR2p7pod8rHvTvHhd8a4nl/ncuc3dQPUbwMP6Po1jD33sr3P3Tm0bzx8wj329Yd2OPOQTpa0PXmO9USSmK0WJkUpYsKpXqbeF4vVVrV5aFwVbOhIFUWsjCTCSqGwqrfvptpQmBGz2vC+JP4UCjoj6OZY33e0EEtXz6WLMfxCEKNaEXiKi8ZrMOyd70N3qOSRrqw+GNxhoGFpGoWpIevmUrn4oaG/+HVbWA+ga7Cs/fUud37T'
'~$b64_amblem += 'N8Cisuiyoxh/4/f2fsXQ2/9+xLLs8a973BxnHNJ3dol6cjFpiM4Nizme8lqWSUWaS1xLRmP5I1VjmoT9UFgAidH4DkYx+9oGsBIazPJ9SSSpiUBfYJtHNwFT0X3N1sLOtHTBGkV1lEX5eoFaoTgn9IbQGUBvGKa2Uc+uXnGiaqyQZA5mndzTU7nwzh3+4j+cZeY3pc7/bdsAALIGzNq4Ee49mdbTvrLHCxXz+uNWZsefe/iAk/br05p0GRmSeYzYeCOgkETc0YwuZLEs8hrRsHGiFWes+2NtX/YPCxY8NpY4HhgIuhPctrDoGWh5E6nUbVdq5ok1x2fV0aSd4sTPgW4/nPiDrOQ9qPPqnSLWSNIEpjPoOa6bS/Wiazbw+b+GPsDVq0lOuBb3m7rw'
'~$b64_amblem += 'f9M3wCNuhKaBfWX3Z6VOXv6kFenzXnxwtur5Bw1Ytjz3NMhdKsZ5jDEay6MIRdY7jTqSU0I8Meyd6NxQNLyJorYqXUSD3lY7wAzoFOhsTEQUDaVXsXH8yNOPxqzqqDWYif2L88Iwg24KvQyyPPI4KwZDs2Gg74TZjPX9VC+fzfnMWZv5ZvnUv6Glzm/rBljYKHtArYGmX7n3GMmZxz5qcPaJ+7gnn35gag/eLYOmeoJXq0RGQOVuaEMTXS50iT4PpobsRCSo+Gqagu8JOqf4WfDzBLqCi5i/raa8utAhqxTTl+xOxYhUwpmA/AxzqS/6QNURfBwpNJqEecS0k5mB5/pOpp9+qMOVb55irvjO14JZw2/Pwv9ZN8DPFEf/q/S2Buza8IM4KSkxex31'
'~$b64_amblem += '1InB7z1jz+z5q/d2Rz5j34zJZQ6aCiLOG3WhJJFgFQrgA1lGowmUjwmImoEfgO8LOlCi/WllWW6kbsRfsz0pSZgYGSnnoytFtN01IWQ6zaGfQj9Fh5mqU9SIIFaTBohBSB3MZTo7dHyrk3HZ1pzLz9vKutpFYql4oL+Vb/Lb+oOfD+aa8HA2BhvCGrsHXz9qzb6DE56yIjvxwCXu6AMndNXyVoBq0gCu5N7hNbCcDQ7xLt4RhUV4DQkq2ZvFLVHmZkWdcTzYgwFDZXdrar8Z5xXnRIeZaurQoRfNHKiqQUkaAokITmHeMcyc3pWpfLPn9JoNc9z0+1NsrC16szaUhr91p/1/bYAf/WbWgPxzIAzX33a/ZL/kcY9d4Z/aVn9CO5EjGpa9l1mVAnPN'
'~$b64_amblem += 'Y7RVzNaoHJlrtqW1+N3a0V5J5gOSI5ho5B8N1nSYwyBFhk4l9xjjA7M5MQF67Qe29HyGrMs833Wq1+3w3HT2Ou5m1Kar2Oz+gt/i0/6/NsBP8HqcD8JqzHtOwJsLCtJweLv0CFbs3+TgJcLjE+VIixxp4SD1+ihrmBizQsOWjIhy+RWne1GcF4NZF0lmefTNLHImcg95rqWpVBZclHt4tjplU+65x3t+MHDc0fM8cNYWNrJgYesa7Nq1cAfofy36/9oAP9Obgqxdg1mzHWF39JFiej79OFbumbJXo8E+LWP2aRp9TNOyh6ArVWWlFcacZ5nCBIr1ivGCVQ8xbzvPhcwIfWvoeqXjPXOZY6tDtxs1G1LvN2ee9ff2efhtu5h/xO91Dfaa7cg11+Iv'
'~$b64_amblem += '4OdPUP9teft/jYmOmW1hH/IAAAAASUVORK5CYII='
'~function Akis($b64) { return New-Object IO.MemoryStream(,[Convert]::FromBase64String($b64)) }
'~$logolar = @{
'~  siyah = New-Object Drawing.Bitmap((Akis $b64_logo_siyah))
'~  beyaz = New-Object Drawing.Bitmap((Akis $b64_logo_beyaz))
'~  mor = New-Object Drawing.Bitmap((Akis $b64_logo_mor))
'~}
'~$b64_merkez = ''
'~$b64_merkez += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLCgkKyEkJST/2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCAFAAlgDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW'
'~$b64_merkez += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq'
'~$b64_merkez += '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwClOxkijD7SIU2JgYwM5/H61AIUUx/KDzzUsn+rbgjjoaAT5mQOAuD+NeizjRElvGQflH3j3pxt0/u0+HBQkf3jUmewppBcgECDjFIYF/u1NuG7ntUmAGbvikxFJIEIb5e5p5hUjH8qfGfvHrljT8gscDH4UDIPs6nJ3kY7Y60G3VScLiptuKNoPeiwEPkqO3NAtULjIC5PX29an2+9Jt9zRYVyKaBIw21twGQGxjNMMKrFn2qWcZjIPfHSicBYsdulFhkYgQinC3T0FTKPlGB2ox7UxXIfIT0NJ9nXqKm59KUAU7DIwhX7vFVpFdZBHAxLMMNir4ClgG6GomQ5zGdjf3gOlRJXVkCMPxFbrb6Yyghm80E4'
'~$b64_merkez += 'P3eKj8GSMJZ4227cBxns3TP5VpalCkGkXgPzFhyx+tZ/hONJLiYM/RQeOO9cNfDe1i6ctLnTRruk1JdDrMb0KkgZHUVka1EkejXWOcRHGRzVqdisTqGOBxjPSqersTod0rnJ8o81w4XLquGk3zXT/r+v1OvEYuniElazPOgeOa7zw/AsmlQNu6cVwKpx3Nd/4a/5BcfNelSdpI46msWX/soPUmoprdl4Ug59e1aM5GxACM4qA46EV1HNcrWcoty0kkQYEfef+lW7s5td8KKXz8zAdPpUbRK7gsMgDgdvrVgShUVFX5QOnqaxnRTd7DMZfMYBFJbnP1rUgJEaPGduOCcVXgQCZsj7oOB6c1qW+nzyoSI9uSMFjjHviiUUldjVyo9u8mXeQnPYnAqo'
'~$b64_merkez += 'bZBJldxyMHmuhTRIsEyyOxzkY4FWUtLeA/JEoOKzhUUVZ6l8rMKztZvMaGNG5wctxj8arzDYz7y2AcEZzXSXUoihdhxxXNz5YnPOeT71rCbkJpIjkmQMNjNtPqeaaWR+Ack+tWVnj2gGztzj2NIpTL/uIhu6YH3fpViK7pgdBTNvtU8g7UzFFwsNX5TT9/NNINNIINPcBZG9qbvJpNrSNtGcVaSwOMmk3YLXK4fAoL1cFkAvI5pBbKDyvFLmQcpUDcg08v8ALUrwIhVgvAPOafLp3mfNHJs45BpXHYrFxRvFDadc5+RwV9ScVTYyoSGJpgXN4ppYelU/Ml/vGjdL3Y0CLhbNJuqp50gHak8+XsAaALmeacs0iZ2SOueuDjNUftMnoKDcSHsPyoAu'
'~$b64_merkez += 'AjOaN1UzcyDsPypBdPu5AP0oGXd9APNUzdY/gNILz/YouBdL+/60m8+tUzd/7Bo+1j+4fzouBbLe9G73qk136J+tOW6j285zQFi1u96UN71TN1H7/lThdRY6t+VILFkt70gI9aqtdJ6n8qBdRd2OfpQFi1u96QNz1quLmNjgN+dKJY88yLQFixmk3c9ahM8Y/jFN85CfvrQBYJz3pDnHWoDNGOkgpPPT++KAJuD1AP1FFRq277pBooA2pIpJA0seRbA7d74BP1FEEEk0bFJ4lAODvPXFPt78WylVSJhn+NAxps2oec4do0QgbcRqFFX1ICC0naPIngj5+65wakNlOcA3NvyQPlPPWq32rPZqkt7uH7RGblJHgDjzFXgsueQPfFMDWHh2EAB7sSMD'
'~$b64_merkez += 'kHIFUGsr9ZpENr5+OdyHjHrW9e6l8PpLaRLPSNYgnxlHaUMM+hGawH1VEBFt50YxgDPSoTbLfKVba1ubpG8iF2VCSxHY1L/ZOpOA8dtKVIyCOhFNi1KWFCIzsLfe2jGacmozKo23Uox0G7gVWotCOWG7siFuIJFLDIzTRNJ0+zufwNaSa3iELJH5gyGJZz1FWF8VgH5rZG/4GRS5pdh8se5imaQdbd/yNKJJWYKLZ8ngfKa0JfENw8rOJFVc5RNudv41PaeJJluI/Pk3x5+YKoBNNyl0QlGPczrqzv4FTzbR4t7hVz/EfSm3llexeUk9m8Zd9qg/xH0rY1LXdNvvIB+1oYZQ/ABzVibxPpc5VpIZnKHcpYA7T6io559iuWPcx/7L1UfL/Z0vFL/Z'
'~$b64_merkez += 'eq/9A6WtG48X4kDWyMRjpIcZ9c4po8aXX/PGL8zRzVOyFyw7mf8A2Vq3/QOloOl6rtI/s+UVof8ACb3X/PvD+Zo/4Te5/wCfaL8zRz1eyC0O5lJpOsKQfskpx6jpSxaTqiyqZrGeSPOWUNtJH17VpnxpO3/LtH+Zplt4qn/dwmNCenmOx/WlzVOyC0e5h65p11FpV2z2EsUIGQWbOznv61h+EIHuNSNsj7WkXqPbmu28Q6xBfaBd26To0rx42gHrmuJ8E3cdr4igllkCKA2Seg4qHKT1a1LUVsdhqOjxWdm9wyOW4GS/c96ytV0+6l0G8nWDZGsJYuW4Ye1dJq+qWWo2L20d5EjMQckHFZ2s6jbp4QurKK8iaRYCvAPzD0FPmly6isr6Hkag/pXf'
'~$b64_merkez += '+E7G8utH822QOIzgr3J9q4JenevSfAOqRaf4flBlVJWlBUMM5HesYt8ysaNaO5qro2qEBitsSVxh+1Rnw7qbN/rIue27it8+ItMz/wAfKfkaiuPEVh5D+Tcp5m07cqeta89TsZ8kTGHh/UlH34D7lqfDol1v/fzRKoH8HJPtUL+IdQlU+W6Ej/YFPXV71rePH+tBO8heD6VTdQVo7ly1sDHq0z+TtiEYCNjjNabMFGFXca52LVtUEuJBuj5424qO4v8AUZotgZvcquDWTpyk7sq6Rq3Gu2VtceRO0v8A2yXcc1YaSNyPKZ8FQ2HGGH4Vz9rbT2zCUW4kc8nfzzTHg1Ca689gyvjG5SBxSdNbJgmbF+2YWrGblvrWijS3WFvPMUYxlEXA9zUo0m0J'
'~$b64_merkez += 'IW8fpnkDgVcGoKzZLVzIAAOOtOA4NaX9nWAH/H64+q1TlhVHZUfcgOAx7itFNMVrFVhk8UbPXj609lUHuahlkzweaHLsJCggnApCN3FKFwue5pcH86uKstRElrF8xbsKvINvGajij2IB3NO5Vc1D1ZY/qKa1OBzQwqRkDxBg2ehFSwt8g45pduaZCeWHoaoRJgdfWo2t4WJJjUk9yKlxRilcZSfToTkrkGqU1o0SltuV9a2iDiq07BY5Qy5BXIGapNiaMRgMdKfDH5m1QMljgUj8Yq9oyBpHJGdoyPaqehCHDRRt+aTDewzVefS5IgSBuUDORW5g546UgyHXI61HMy+VHMMmOowc4waYV+bmtPWLcQ3IdSPm5x3rOxk8etWncnYkSDedqqWJ9KW4'
'~$b64_merkez += '06WDb5gC55rc0aBY7USDlpOSaNZjBtlf+62Pzqb62Hy6XOdMGOuKb5OMcdanf71alrpiXWn+YoPnHOCTxVPQSuzCaIBiD6UxY8kCrEqFGdWGGXjFRqPmFAXFMC96TyF69q2I9LA017qQkOV3qMdB6VmN90elCsw1RH9kRjjP61dtPD0l4AQPLB6FzgGptFtUurj58/uxuHua6AHeM457ipk7FRVzk30h45zAyOHBxgiopNNZVz05xg9a7Z4VvRGksskTp9yVDg49DTE8PWYl3zSTS+oJxz65qHVUdx8rOHayZDtYkH3FNNngj5uvtXbXHhuG4Yt9rmzg43KD9MmuXvLaW0uTBKMOnWnGpGWxLTRnm29Gzj2pWs2IyGH41N3FdT4c0OOWL7Vexh1Y'
'~$b64_merkez += '7olz1HuKc5RirsEm9DmLXQdSvFZraBpFXqRRXpqQxKoVV2qBwB2orH26NOQ4HNGQa6dfAcm4btQjx7IalHgSMHm8P5V08yOfmRyuQEJwd4PHpim59669fA1p/HdSn6VKPA2m4/4+Ln/voUcyFzI4on3pM12jeBtP/guZx9SKhbwLCfu3jAfSjmQ1JHI5ozXUyeAzx5eoKP8AeQ0n/CBy/wDQRi/79mnzIOZHM7vlFJmum/4QOb/oIRf9+zQ3gOftqEZ/4AaLoOZHMZpVbDBvSuiPga7HS6iP4U0+CL8dJoTS5kF0YL7d5IYNnnI7UzPvW/8A8ITqPaSH86ZJ4M1VR8ghc/7+KFJDujD604HHStf/AIQ3WP8AnlDn/rqKX/hDtZ/55Q/9/BTuhXRj'
'~$b64_merkez += 'UZrZ/wCEO1n/AJ5Q/wDfwUn/AAh2s/8APOH/AL+Ci6C6MfNPh/1q/WtX/hD9ZH/LKH/v4KfH4R1dXBMUWB/00FF0NNGFLjyZP90/yrmtBjB1SMhvX+Vd/L4O1JbSaRzGpVGYjdngA1594eVn1i2QZy77Tjvms5vsXDU6n8Kq6t/yDLr/AK5muzi8ING5LxFx/dZxiqviTw8lr4e1GdrWNSkDEEHOKcqitYUVqeOxniuy8LQyzaYojRn+cjIGcVxgwcYFep/C6JpNEuNqFsS+lc8XZpm8lo0WbPQWYBrjgf3BWhHpduiui264YYOTmtoWUp/5ZEU9bNh1Rj+FaObZmoxMiLTo0QIsSgDpxTHstgOFx9BW8ICP+WbflQbYt1jb8qzd2VZHMPBKvQE1'
'~$b64_merkez += 'GVlXqprq1tAOsLflTZLJX6wn8qXKPlOULMOoNNDnPArpH0tWP+pY/hTfsEMX3oSPqKLIXKznf3r8KrUotJ27Guk8qIdEA/CmlEHGKaQcpzhspB1FMNo/cV0MkaHsfyqB4VPr+VUkJxMF7cqOlU2hw+T9a6N7JX9fyrE1CPyrtoxkgAHpWkFqRJEGM1LAm9gT2qLcAOMVZtiFXJ7+taSJiWTgYpDjBFMLqe4ppcetZmhOoBUUrACoElOCOOOnvTmkHrQA/ioz/rfrQZB2NMZ8MGyODQgLKnNLiow/zYHJNP2yf3WNFgF4qpqA/wBHYrjirfluR9xqoanDPtVgj7VHzHsKa3E3oZDEmtPRY2Jkcj5cYz71nFzVvSjI94iLk5zwPpVy2JjubeRSPjGR'
'~$b64_merkez += '2p5t5RwYmwKikDRKxkBjUcZbgH6VkaXMbWGDXhP+yMVmk4ard1KJ5N3TA24NV2RQOtarYyb1Om0kZ0+E9OD/ADqPWP8AjxOT/EKSx1CGSAAsse3AwT1qlq04lnGxwy7ex4zUJamjfumcRk10eiMBYR5P8RrngWq9pcwjaYSPtHlnbk9TVTV0RF2Zn3eftE2Tn52qBCA65pzEnOc5PWmrncKAOm1C4aPSyCBubCEelc6/NaupXUci+Uh3AhWyDxWZgEnn/wCtTjsEndmn4c4uJf8Ac/rW4Ww31rntImMF0Qq7i4x6YramlHBAOazktS4vQn3qR15qzbXSthHJ9mrNEgwODS+aMd/yqHFNWZVzqYdLllVWiw6Hpg15rqW77fc72JZZGBz7Gu58P661'
'~$b64_merkez += 'lcpHM+IWOCT2rhtTYNqV4ynIaZyD680qMOVsU7WVimPy5r0bQoWOjWbBTgxjnFedYOK9g8LXEQ8Oacp2ZEI60YhXihU9yoIj3GKK3i9u3UR0Vy8jNrLuZAl96PM9z+dMABo2ivQOJpD/ADP85pfMFR4WkwKLBZEvmgd6PNH96odpNG0+1IdkTCYf3jTvOX1qDafak5/vCgLIseap70eatQDp94Uf8CFAWRP5o7UebUHH96j5f71AWRY86kM3vUGV/vUm5B/FQFkWPO96PO96r7k/vUbk/vUBZFnzvpR5/wBKr+bF60hki9aA5UWfP9MUecfaq3mR/wB6mmZB/FQFkS30xNjddv3L/wDoJrw/w46DWbFs4xKox6817NeSq1nc/MP9U/8A6Ca8S0d4'
'~$b64_merkez += 'rfUbWV2xskDfjmpkXBHv7zEMaxfGExPhTVx62zVeS4EqK4P3hu/OszxY+fC+qj1tmoexKirngqttQeteufCGXbol1tP/AC2H8q8k29K9N+E9w6wXFuCAh+cjHesk9UdM1eLPSfOJ/iNL5v8AtVW3k+lNLn0/Stjl5UW/O/2hR5vv+tVA5z0pd59BRYOVFvfnufzo8zHeqvmGgSn0osFkWvMBpN6nrzVbzvajzvaiwWRY8xPal3qew/Kqnnj0o8//AGaLBZFvevoPypd6+g/Kqfne2KPOpWCxb3ew/KoZYIJwRLEj565Wo/ONJ5x9aLAQvoWmSf8ALrGv04pBoWnr/wAsBj61P5x9aUSmiw1oQf2Hp/8AzwFA0Ow/54Cp/NNHmNRYfMyEaHp4Ofs4'
'~$b64_merkez += 'zS/2Lp//AD7KamEhxS7z6UWC7IP7F0//AJ9VoOi6cf8Al1Sp959KM0WC5XfQ9NkGGtl/A4qH/hGdK/54sP8AgZq/uHvS7h60WC5Q/wCEY0v/AJ5P/wB9mj/hGdLxgwsfqxrRDD1pc+9AzMPhjSgDi2BOOATwTWG1v5Tso8KysQSNyycGutJznmgt/nNCFdnJFJWHHhecH/roaaYJmUg+F5T6ZbOK67eB1z+dKHXPU/nTuF2edL4c1Z2x/Z86/UcU/wD4RXVv+fVs16Fvppk56mjmYzkdM0W6s4WS50Fbxi2Q7NjA9KtSae0iMp8MIhYYysmCPpV+90i7vLl5otZurZWPEa9Fqr/wjl/n/kYLs/hRd9x6djKbQ9TBIi0mFV7b+Tj3NUdUsNQ0+BJb'
'~$b64_merkez += 'm0hgUvgMg5zXR/8ACOX/AP0H7umT+E57pAtxrVzKoOQrKCAaafcG0cQ77nLE5Jpuc8YrsT4ChPXUZP8Av2KUeAof+gjJ/wB+xVcyJMzRdHbUbPzhYyTgOV3rNtH0xirF34aaOB3+wPCQP9Y0+QPwxWpb+E5rRPLt9buokznaigDNSHw5eD/mYL0/gKm41YwNN0y6t7hbq3ls2aPjEj8c+xrY+1az6aR+JFLL4MhnbfcajcTSHq5HWm/8INY97qb8qTdx6C/atZHT+xx+Iq9YprUs8TXMOnm2Jy5jHJHtVD/hBrD/AJ+pjV2Lw35SCNNWvFRRhVDcAUvkGncPGEi2+jNHHbbmnYIGUcp3zXAMZU+8GU+jDFegnQXxj+170/8AAqhn8JwXbBp764lY'
'~$b64_merkez += 'DALHkCnGVgsu5we9vX9K7PwKskdtc3EkiiORgihm5GOvHapf+EKsM/6+bH1oHguxz/rp8f71NyTFY6Tz0/vx/wDfQornP+ELsP8AntP/AN9mip0FymyDnvQR7mjyyOhFJ5b/AN4VoZXDaf7xo2n+8aXy2/vik8tv79AXDBH8Ro/4EaPKY/x0eUe8lA7h+NJz607yf+mlHlD+/SC405z1ow3rTvKH9+lEQ/vCiw+YZ83rR83rUnlL/eFHlr60WDmGYakKk9RUmxf7360m1B1agdxgU+lLj2p2EH8VJhPWgLjdvtSED0pcr70oI7A0BcYQvpSYX0qTn0oxntQFyre7fsdxgf8ALJ/5GvD7TBuEGM/NXut2mLO4/wCuT/yNeF20hjnXbjO4VMi6Z7hb'
'~$b64_merkez += 'EC1g9fLX+VZ/ilx/wjWp/wDXu1alrETaQHHPlqT+VZ/iqHHhnVDj/l3an0IT948NHIFeg/C19r3H+7/WvPRwB9K9D+FI3z3QI/g/rXOt0dMvhZ3/AJxpfOPpUwgGOlBtwfWuk5LkIm9qXzal+zj3o+zigfMReYtKJF9ak+zCk+zClZC5hodT3oytO+y+9H2cinYXMJxShc9BS/Zz6GjyD70WHzibT6CgKc9KcsDD1p3l4780WDmG7KNvtQVP96kwf71OwcwpQ9lpMH+7Rg+powT/AHqmwuYMH+7SZP8Adpdp96TafVqLD5hfm9KMOegFJg+ppw/Giw+cTa/pTgr+tIQT60mz6/nQLnQ7Y/rR5b/Wk8s+/wCdKEx6/nRYfMhdknbik2yjutKEJ4Gf'
'~$b64_merkez += 'zpfKb1NAcw3a/qKQhs04xt600xvn/wCvRYOYQhqTmnbJR2oxKO1Fg5huT60ZanbpP7tL5kn9yiwcw0FqXLClErDqlL5x/uUrBzDN7elJ5h9Kl84/3DSeeP7lFg5kR+af7tAl9qk89e8dHnqf+WdOwcw0TL6UecKdvB/5ZUb1/wCeRpDUhPNWgyrS7o/+eZpC0f8AcNIOYBKnel8xPWm7o+6NRui/utTsFx273NJu+tG6L0ajdH2JosHMG760BvrSh19TShh60WFzCZop4JbuKKB3KPmqv8RpftA9TU32D3o+wj1rU57si+0j1NKLtfQ1J9hX2pP7P+lAczGfak9DR9qT+6ak+w46kCkNmB/EKLD5mN+0p/dNH2hP7rU77Ko/jFHkp/fFFkLnGGZD'
'~$b64_merkez += '2P50nnJ71J5Keoo8pB3FFhcxH5qe9J5gPc1L5ae1GyP1osHMR7lpQy0/ZH6n8qNkfqfypWHziblpQ47ClxEO7flR+79TTsHOJn2pwY+gpuV7A0Fx70WFzsdu+lLuxzUW80u9vSiwc7C7cNZ3AH/PJ/5GvC44VWUEuMg5IxXuo/eHa65U8EdiK8U1XEGrXkcagIkzhVHYZrOaN6Er3PYvD9wZ9HtXYlyU61F4tcf8IvqvGP8ARmqHwpM0nh+zJxnbzil8VsT4Y1Qf9O7U0vdIcvf+Z4Vu4Ar0P4Qtm7vR6R/1rz0r8orvvhISt5fD/pmK51ujtqO0WepZPoKMn0qATH0pfNZv4a6bHncxNn2pN30qHe3pTSzehosHMSmU57UGVvao8t6fpSgt6U7C'
'~$b64_merkez += '5h4mPoKXz/YVHj2pw2/3KLBzC+f7D86UTA03C/8APM0bR/cNFg5h/mr3zRvQmkCr3UijYv8AdaiwcwuI/U0Yj7E0mwf3Wo2DsGosHMLsT1NGxfWgKR0DU4D1VqQ+Yb5Q/vUvknsRTioP8LU3KDu1GocweSaBDSeYvQGnK47kUWDmARYp2weopu9fUUbx/dFAcw7A9aQkDuKTcv8Ad/Wkyrdv1osHMODD1FG70NMO0en50Aj2osHMSeZ9KQt9KjwPWmn60WDnZIXPfFJubrxTM496US47CnYXOO8xvagSN/s0n2j/AGVpftCDqopWHzjg59qC/sKBcRHqpH0pfOix0NKw+cb5nsKPM/2RTvNi96XfEe9Jpj5kN80f3KTzFPVKkBQ9GFLhT/FQFyEs'
'~$b64_merkez += 'vZOaTd/smp9i9jS7KAuQbl/uGlDIeqmptn+zRt/2aLBciJj/ALppMx/3T+VSlT/dpNp/u/rRYOYj3J6N+VJuT+6fyqXA9KQjn7tOwXI9yf3TRvX+7+lSbM/wik8vHYUBcZv/ANmin7T7UUBcytM137XGrSYx0LYxitFb+FyVVwSOSB1H4VwenXn2Wbkny26j0966GF/JcyIBucYJxyRXnU8XKm7T1R6dXBxqe9DRm6LuL1p32mH++PyrItrjMbtcPHG4Y4xnBX1PvVhCrqGVgykZBHQivSpzhUV4s8mpGdN2mi8Z4j/y0H5UhlhP/LQflVPGaMVpZGXOy5uiP/LQflR+7/vrVTHtRgetKwcxbwp4DAihox2IqoBjo1O5/vU7BzE5jAHWm7V96h/4'
'~$b64_merkez += 'FRj3NOwuYn2pR5cfrUOD60YPrSsHMSmOPsc0bE9KiwfWjn1osHMSYWlAX0pmD7/nSHINA7khXPQCk2N2AqPLDvRvf1oFckUEMOnWvE9cOzWL8/8ATd/517Ssjbh9a8R1+T/idXw/6bv296zqHVhXds9J+HcvnaAxJyBLge3Fafisf8Uzqn/Xu1YnwyuUfR5oeS4l3Yx2xW54q/5FfVPe2btRFe6TU/i/M8LHQV3vwm/4/wC+/wCuY/nXBDoPpXdfCmZItUuUfkyJtUep61zx3R31vgZ6gAB2o+gpw6dKPotdVjyrjctS7n9vypefSg4oHcTLeopPm9RS4Bo2470WFcTJHejcfWlwfWmlT60xXF3f7Ro3n1puw+tKEPrSsFxfMP8A+ulExHYGmGMn'
'~$b64_merkez += 'vR5D+op2Hccbhh/CKT7S390UnkyU4W7HufyosF2ILlv7opftR7rml+yt3J/KkNuR3J/CiwrsT7V/sUfaQeq0pt2HrR5K+j0WBNh5yH+A/lR5if3TR5UeOj5pPLUf3qLBcdvj/uGlEsf9wmmFAB0am49jTsHNYmMsePuGkDwk8rimYFGBSsHMP3Qk9CKNsZ6NTMD0o2j0osNSH7E/vUeWOzcUzaP7tGB6UrBzD/L9GzR5XuKZx70ce/50BzD/ACvcU0xe4o/OgA+ho1C6EMXoaaY/epRn3pdn1/KmBB5eO9G2pvLPY03ym9RQmIi/E0Djual8tqQoRTAbuI7mnCUj+I0hBxSbTSdhpsl804+9R5jH+KodppQCO1TYq7JTI396k8xvWo8N6Uvzehos'
'~$b64_merkez += 'FyTzZPWkMsnrUfzUo3UBceJ5KX7Q/fFM+bvRz6CnYVx32k/3RRTCD6UU7Bc86U5HH0Fa+nanCuLaWcGVffp7VyWoas7IY7YBAeM9DWT5ksUm5pGVh/EeleV9XutT3fb2eh6vww7Ee/Q1PbXPkkAjcgGNo4x9K4bSvGtxbxpBdrviGMcc/nXV2Wo2mpR77eRc9ShPSudwqUneLNW6dZWkjZW6hZ0TcA79FJ5OPSpcL3WskHaQVwCO+ORVm0nEarHKzvj/AJaMcn8a9ChjlLSpozysRl8oe9T1RexH6frR8h6KaQGIjIOR60vydjzXfueZtuIV/wBmjA/u0uT/AHhRn1IphcTAH8NNJ9qk3e4o4PegQ0BsUYb2p4Re7mgxr2egdxmG9qXB9qXaAfvZ'
'~$b64_merkez += 'oz7UBcb83pShWPajzKXzBjkmgLgFJ6qaXZj+E03zB6k0eaKLCuSLgEHaa8Z8X2v9n+I72AlXy3mZx/e5xXsfn+1eS+Pxv8V3Tc8qnH4VnUWh14R+80dD8KnEgvFBAwoOPTmuq8WKR4X1XgY+zN3ri/hlOILu6j25LoOc+ldb4pnLeGdUT/p3alD4GOtpWXyPDAGIFdl8MjjXUycDJ/lXH5wAK6/4bts1pG44P9K5F0+R6M/hfo/yPXi+OmKb5hqD7WR6flSm7B6132PE5ibeaTcKiFwhpwnQ+n5UWDmJNwpM+maTzh2x+VHnDuKmw7i5+tIXx2NBmHZTTfPH9w0BcduPoKOTzgU37Qv9z9KTzwf4DVCuP57gCjfjtTfNTulHmxf3D+dFguO83H8J'
'~$b64_merkez += 'pPObsSPxo3wnrkUDyz0aiwXFFw4/iNKLhs56/Wm7UP8AGKTyMn5SPzpBdkpuWPHFM3sehFNMLDt+RppT3pg2P3Nn7wo+Y/xiojGfWk2PTFcsY45agKv96q+2Sj5/egLljYv96l2Ds4/Gq3zf3jRg/wB+lYLljaf7wpdp9RVcMR/FmjzD70WFcsYH94UbM/xVX3H0NHXs1A7ljYPWjYBzxVf8GpfzoHcmOfWk3N61F+Bo3/7JpBclLuO9AlbPU1FuJ6A0u9vSiwXJPMak8w1GJGP8NOUO3RRSHcf5hpGkPFPS0kfsBUq6a7nCtj8Kh1Irdgnd6FbzT6UolTHTNa1p4VurnlWbb/eIwKuvpWiWaBZGlvJu/lttUfjUOvTR1Qw1SWxzvnIe2KUSp2Nb'
'~$b64_merkez += 'oSxjkzDp0Hl9hKN5/OoTZWzMWFvGMnOAOBWbxMexssDU6tGV5iY6UeYv92tdbSEciJB+FP8As8X/ADzX8qX1mPYf1GfcxdwPQClrbFtGP4F/Kl+yRnqi/lR9aj2K+oS7mHub+7ml3Hulbf2CDP8Aq1pRYQf88lo+tR7E/UJ9zC3A/wAFFdPAltDHs+w2sn+06ZP86Kf1qAvqFTuj5ut7Alt856jAUHt71dkVWQRkAqRyDSKMIAevND9V+ldCilsXe5Qn09vMLwt0H3G6fhUVvqE1rIhjPlOMgpWp/E34UySCOePDqDzwe4qJU0y1No29H8YRzbYrzh+m6ulS4ieMOkilGPBz1NeXXNrLCwfiRScZAwVH4VZ03WLzTpVaNllRGBCtyAexrz6uF7HV'
'~$b64_merkez += 'TxHc9LJbK7ZGQg54Pf39RWhp4kuwY2KCRAMEHmT1OO30rmdN8RwatLHGRHDMc7wTwzex9K2cS28gYbkbqDWEatWi7JlzoUqyu1/maG1lyDkEdaQfU1YguF1KLaQFulHTs9QOWBwRgjqPSvYoV41Y3W54OJw0qErPboxMZ43GjYP79JkntRg+grc5QK4/iNJkDuaM460hwewpiF3emaA3uaT8KSgB+frRvxxgmk49aOPegLi+YP7tHmA9qaeaMUALuHvXlnjx2Hie5IB+6n8q9T2n1ry/x9IR4klQAZCLk/hWdXY68H8b9CfwBJKdcHB2FGzx7V2vic/8U3qeOP3DVwXgm9mt9ciTgo/y4+td94oyPDmpj/p3aph8LNMSv3sX/W54n1ArrfhyM6yB'
'~$b64_merkez += '/npXIgkCus+G7A62P89q5VuvkehU+GXo/wAj1PGPSj8qbPKYoJJFTcUUkL/e9qxItegmZWv5XtFPPlbCGrsqVOXZXPIoUHVe9kbhcKN2Rj1pYFe4jMkakqCQc/zrB1vxFZ7VtbN40iA+Yg4JrqPAl/p02jst1cQKVc8uwHHtnrXH9clz8qR6ayynyczkyvhlxncuemRS8j+Kt4nTDIyy39k8LHHzzKP1zkVmalBZQTCO0vorgMNxEbBtv4itqWJjN8rVmceIwM6S54u8SsCf79G7/bppB/vCgfWumxxXFOD/AB0bRj79JuWjPt+tFguLj3zRgeopMfWjafWnYVxdoo2r3zSYI70hz60CuPAjHXIp22L+8ai59jQBzQBODEO5/Ok3J/eNR4HpRj/O'
'~$b64_merkez += 'aB3JQy9iaUSD1IqHp/8ArpM/5zRYLljcR/EaDJ/tVBz3Umpo7O5mGY7S4f8A3EJqXoWk2JvB6MKQnPoacbaVTgwShhwQV6Vct9CvrvHlQj/gThf51LnFbspU5vZGecDsKTI9K0ptCv7dtjom7rgOG/UU6HQ7iX78kUX+9k/yqfbQXUtYaq/sszCfrSb2A71sS6C6NhbiOQY+8oIB/OpbfQLb/l5mnH/XID+tT9Zp9zRYKs+hh+Yw9aN7dwa35NAtlcfZ5J2THPmgA5/CpLbRLRDmWAzexcj+VQ8VTLWArHOhvU0uc9x+ddPNo1g5Ux2ghwDnDls/nUttpkFq2Y44z/vKG/nUvFwWyNFl1Tq0coATnHP0p4t55ASsMrAckhTXYz24uNgeOFdhyNkY'
'~$b64_merkez += 'X+VPjidEKJI6qRjAPBqHjOyNFlr6yOXstFvLwZhty31IH86uWuiMZWSaWOAqcEuc8/hW2LRcdsU4WiHjuKwliJM1jl0OupSGl2NuAHuWmfGQYRlfoc1PFPHAn7mxjEn9923D8qsfZgO1KIBWTm2dMMNCGyKt3dXt8AssmEH8CDav5VWFoa1RCPanCH2FK7NuUyhaNThaMe1anlH0FL5fqKLhYy/sh9KPshrU8okcCoLq4js4vMlbaD8q8dWPQUN21YWsVfsx64NH2ds9Ku2+6WJHO0ORhwpyAe4/CnlADQtQRQ8hvQ0ogb0q9tHpRtHpQOxTER/u0VbxjtRRYVj5oHVfxpW6j6GqX9r2vBy/H+zQ2sWvH+s6f3a9fmR5vKy7/EfwpR0/GqB1i1HO'
'~$b64_merkez += 'Xye22nLrFrjkyDn+7RzIOVlwdOPeq9xZJLmSM+U4XqB1qp/ba5wIWPXnNKNaJBH2dufepcovcaixG32+PMJBUcP2+tdDpnjaaySOC8xdQnld3Va519T80FGsy6ntmq+JCR5Ns6rnJB5/KsKkIyVjSDkndHq9pqFrdxrPZzneCPlP3l461twz/wBoxl9v76MfOB0YeoryLTZ9QtCHhglGDnBFdv4a1+8uCvn6fPCVJ/eqvB+vtXEoyoy54M6JqNaHJUR0TN9KARWzp72U6gzWsJduSW6itQadZ8YsIMfQ13xx0Gtjy3ldRPdHInYT0NGIx/CTXXHTLP8A58ofyNNOl2Z/5dIx+dP67DsJ5ZU7o5IlP7ppPl9q6s6LZN/y7KPpU66Fom0eZYzE9yJM'
'~$b64_merkez += 'ZoWNh2I/s2quxx42/wB4UvyjuK6/+wtD/wCfG4/7+0jaFovaznH1kp/XIB/Z1Y5IMvqtG4eq11LeH9KP3beVf+B01fDmms4DB0U9T1xR9dpkvL6/Y5gEH+IV518UIlGo2TDblojkjqee9e5f8Ino56XU3/fuvIfjfpdtpeq6YlpK0qvbsSWXGDup/WYT91GlHC1ac+aS0OT8J7F1q15ZiZAB+deleK1I8N6pkg/6O1eV6CWi1CFxjIYHNe5eL9Cs4fBOrXA8zzBZF87uM4FL20YXT6m1WhOpKMo9D5vCkgV13w3ULrqZ6c5/KuUTG0euK7b4S2yXXi63glG5HzkD6Vi2lr2Olxck4rqelHZ/eANMkhglILiN26ZKgmuoupPDWiTrFfSWMErDcqzN'
'~$b64_merkez += 'yR61c07UPD2r70sIdLujGAX8oE7frWv12PY4Y5bPujz268OaRez+dPaRO5AGRx+gqppWjWNzavG9qHjgnlSMAH5RnpXqcsmmWM8YcWtq8mWRCMZx1xms/wDtrT/BumXU9zfxeVLcPOFRAWYsegHfFZ/XI30ibrL6lrORwr+GtMmh8ptPDJu3AEHOav2GliwhWCysWjjHQKtb1p8S9D1u+hs4FvJ7mQ7UUW36/Sum8naeABj0pPGNP4QWXOSs5nEx6Tqcv3NPuDn0Skk0zUYm2SWUyt6Fea7pRIvR2H0JpSjtyzMT6k0vr0uxSyuPc4SPSr+Xpbkf73FbcHhqy/5eHumP/TMgfzroRb1L5C+grOWLqS20NqeXUo76nPT+HNMaPbAt4r+rsCP0pINB'
'~$b64_merkez += 'tIj88Am/3yf6V0XkD0o8hfSs3iKj6mywlJfZRjTaTp8kYVNOhhIOdys2T+dOt7Jbb/UxxjH95Qf51r+So/hpPKHpUOrJ7s0VGC2SOSTwzhsPOWXPVRjNXovDmlAfvPtzH2ZQK6D7OBR5C+grT6zUfUxWBor7JzUvhyyMu6HzwnpIQT+lWYNIsIh8+nwy/wC8zVueQPSjyV9Kl16j6lrC0l9lGHJo9mZTJHaJEOyKSQPzq3AsluMRpEB7xqf6VoeUv92l8pfSpdST6mipQWyMt7USyGRkj3NycKBUiRyRf6uR0/3SRV/ylHQUeUPQ1F2UopGcYCSSSSTySe9KLcEcjNaHkZo8ge9Fx2M/7OFHAxSiEVeMGe1H2c0BYqeSPSlEQ9KufZ29aBbt6UBY'
'~$b64_merkez += 'qiEHtS+SKtCBvSl+ztTCyKoioEXNWhA1KID60wKwjxShas+Til8gGldC0K4T3oC+9WBAP71KYlXHNF0F0V9lKEx1qYiNepI9Ko63rNpoWmT39w67IlyFZsb27KD6mi4XRawFBJIAHJNUF1/SXuIoI9Qt5XlfYqxuGxxnJ9Bx1rzbVfjbMt1c29jawSQPt8mV1+6pHzKw9a4GaTzY576zLB0cKWU4O32pXZzzxCXwnuyfEDw68rxpdTPscxlliJXI9/Srlj4s0fUbW5uoLhjFbcSFkKkH0A7mvnOPxFPZOVw209QO1a9trU8tqyJM0Qb5jEOAaibqR1M1iWdxqXiN9YvXu4pZ0UsQkW8jao6AgVo39/fX8MImuCzKvCj1rz6x11baZpWKecBzu5B9'
'~$b64_merkez += '6pah4knfU7VkuphLG2fMz/q8jtXLKjUm9CPaHodjqOq6Pp09vG6hLhixlOS6fT0rqNK8XWKeHo73UpfIeFvIZQNxZu2B345ryG38Xz3KSWsriXcAoc8E/Wp5Y5rHbcJOZJI23IvUKfWnTU4P3hxquOx7pp97b6pZxXtqxaCUZQsu0n8KsEL7Vx2jeJ2n0yEi4WSRVxJhgxVu4OMVO3iN8/fUfWuvmOtS0OobavYUVyh8SsONymilzId0fOq2qNyNpGccN1pzWah8HgduecVIkkYZgWChVHSmNP8Avo1yuDxknr7163Kzz+YcllC7FVYgjk571FJaxq4VHLdsDsanluY4pRvYA7c5HNZ816ZN21dhJzuHWhU29gdRIvPYLv2xsMgAkE9KkNhbbS4k'
'~$b64_merkez += 'dAOCOvNUINRMYUOm/nlieanfU1ZnjILAn5SKbpSEqsTUihgWMK8ZKjqyjBq632O2hBUcg8Z5zXNjVZ0HGCfWoX1SeTIbGM+napeHbGsQkdSmp25iAUBZN2CR6VNDrflQ+XuPl7s/KdpNcct7ICcdPTFdhpOgJqup6faiYxJdypG7AZKg+nvUvDKKuy1iHLRGzo2uyeeptkkcAcgAs1eqeEdQ/ta0k35DQkLsPBGazvCvwym8L+K7rVYNQWOzB2W9uq7y8fcOT0Oe4robHwtFp+sy6rBczGWcuZVP3WDHIGPb1rgny3907Yc1tS99m+lH2YelXMD0pCB6VFyyp9nHpR9n+lW9tJtouMq/Zh60hthmre2jbRcRU+zijyAKt7RSFRRcCt5VeNfHqNo9'
'~$b64_merkez += 'S0p8EL9nYZxxnd0zXtuBXl37QIB8NaWOn+mH/wBArWg/fRnWXuM8ZspljuIyzYwRyK+h/FrRXPw21S4gcSRNpxIYd+BXzbEdkinGcGvoWZg/wUuGx10tufxroxC1izChsz5sSP5R64rsvhfvTxPDsvBZPg/v2XcE49O9ccjfKB7V2fwpsIdW8XW1jPny5QQ2OvSqnbl1FDc6C/8AC9/rOr6hNca1p80scu0zzyEeYCMgjjpiuy8D3dr4UtU0y4n0wLIzSSXEdwWZ3x2XHArak+GGln7lxMoqFvhZYnpfTD1+UVk5UmrNmijUTvYs6prnh+/tzDdyWl3EPmVTycj0964rVvDmn+InsWsbzUI0BIlW5bzCin+77+1dfF8L9NQgvdTOPpjNa1l4M0uy'
'~$b64_merkez += 'xsR2I9WqeanH4WVao9zkdA+GT6XqEOp2GtyLcQ52GS2BUZGDkZr0eON/LQP8zgAMwGMn1xRDaxwABAAB71LkisZSbNYxsN8v2oCH2p26jdUlCBKkyPSmZNOwaAFyPSjI9KMUYoEw49KTA9KXFGBSAOPSjI9KTBoAOaBi5HpRx6UYoxTEwwPSkOPSlwKMD0oAbvUdRR5kdLtU/wANHlp/doC4odTSjBoCAdqUCgLi7aMCk57U1WVgSGDAHBwc4PpTC5J+VGR7UyjJosIcSKTIpuT9KTPvTsA4n600saQn3NJmgBSTTct60jMaYz4HUUrABB9TShOepNQPchTyRXN618RNH0LUrayurjImDFpYyGSLB6NjkGgTaW5jeM73xP4CaXUrO5Go6RcMcx3Z'
'~$b64_merkez += 'Be2kI4we6Z5xWbqXi6Lx38Prn7LHt1O0aOW7thgkKDy656r/ACrzbxF4nvteupI57+a5s7eWQwKx42liQfr/AErJDzZMltK8EpQoWRsblPUH2NacvRnHKtdtLYuXywKFlMmPM4EeOR71XjvpLVkZGIGCOOmPcVUkKsobcWcjGT2qNSzLnsODTUNLHMzQ86KQ7mUNu64p5vnMax5VcdHJ5rJAm3AqpA9T2q2VU4ZGyvc9M1TiiVoSOZmcMX3KO69qmI+8z5beuM55HvVFrhgNqHao6+9A1AICrcgjBpcvYZbT9yV2Asp6jd0qddUm89R9qdgg8tWHXHofXmobWOaWE3CKj4B+TPJFM0qx+1XrcYRVySfU1MuWzuCOz0nVpIFWJAvlk/OAMEn1zWyL'
'~$b64_merkez += 'qQrls5xnGa42OKaCN1BZiPTrn1q7Y61esyxyQiQD77fxAfSuSpBvVHRTnZWZ0puSRnJoqCGZLlFdOQc8MMYorndze55McgcetOP+s79etI3QU5+Hr648oST71MxT25x65puOvtSQCqO3vTjw4+tJ0CnHNLJxJQIa3agUrDJFNGSOKYAOo+teneERnXdE/wCviKvMyANvFd5pF1JDJY3ELFJYnVlYdQRUT+FmtL4j6VZfmPPekwKy9C16216zE0JIkXAljPVG/wAD61pZPpXgntC4HpRgUzmlGaQEOoaha6TYXF/eSGO2t0MkrgZ2qO+K41/jR4NS7ihF9OYnQs0/kthCOi468+tbfjld/g3WlJ4Nqw4r51XTISquVOSBzXdhMPTqRbnc5q9WUGkj'
'~$b64_merkez += '6R8OeLdF8WxTz6PdG4S3YI5aMrgkZA5rVIX1rzT4H28dtp+sKgAzPGT/AN816RLKkEbSyHCIMk1zV4KE3GOxtTk5RTY/C0YFVrW9W5ZlMMsTABgHXGVPQ1PWZaY7aPQV5Z+0IAPDOmY/5/T/AOgV6livN/jzptxe+DYrmIL5dlcCSQk4wCNox681pRfvoip8LPn1SSVy2Bmvd9I1FtQ+B+qqwUfZbSWBSv8AEBg5P514OoG7BNe1+FDn4H+ITnok3H4CuuvsvU5qL1Z4UpO0fSu9+Ch/4uBYA/7X8jXBxn5R9K7v4Ln/AIuDp/0b+Rp1PgYqfxI+mMCgUfgKTp7V5x2i0nNKPrS7fegBOfSkJx1FOKj1pMAdeaAG59qM+1OwPQ0YHvQMTNGacAKN'
'~$b64_merkez += 'gNUA3cfWlyacEx2pdvtSAj3fWlD5PK5/GpMe1LsFMCIBj1pQretS7RRgCgCPa3rS7G9afSZx2+tAmNCHOM9ay7zxFpdvpmoX1vdQ3v8AZ8Rlmit5VZgB2PpVnVtU0/TbY/btSj00Tgxxzu4Ug46rnuK+Wbq2+x6lfpY6hLdQPK2ZwDH54z/EKpJdTGtVcNj6es/E+kX+gDXoLpX0/YHZwOY/YjsRnpVa78c6Ja3bWpufNKx7y8Q3KCei5Hc189w+KL+y0FNAh2xWTTtMx6b2OOv0xWtYXr275jberjk9j9KyqSa+ExeIfQ9NuvG+oSXU01qfLt2UFIpMEx468j1qO2+J9yzRpc2dvF+8HmupJUR+w67q8duvEGof2gzmdI2hLIpTkEe/vVOHxHqT'
'~$b64_merkez += 'XezzBLH3DDp9KzjTq73M/byue4W/jbUdQvGENxBBDGHmCuP9YB0T+tU9A8Uz6ZrN1NfTO8E6lmiAxvlJABHpXmf9qXEs0Sxz7ZJGBQr0B9q6GS6Wa3/fysZFHD45Yjv7VnLng02xqs2e22+oW13LPDBKsj25CS7eikjOM1HLqkEOoCxlKxsYTMGdgAQDgj8OtfP0fiu+tbKa906Ewuf3cqyOT1H3+OprPg8X6heRpDeXUkpVt2WOWzjHX6dq6Iyk1exo8Sux9LJdwyxrKkqyRsOGQ5BFMe/gjGWYV4hpfi/UrKOW1slRVkG3zmBzGPbtXY6fLOiNPPczTzOApMi7eB04oVS5rCqmdu+tWyfxCq76/Bzg1yUt0T1Iqo9zg8uB+NHOXznYPr0Zqu+t'
'~$b64_merkez += 'o4OG5HFcjJcYHDdfeqvnOzbd7L64NJzJ5zr5dZC/Nnd3AHc18/8AiacnWL12VY3lmZygYNtz2JHeuq8Y67rNhvgsIHWDyvnu8Zxn09K87iViS7Es5Off8a6KMX8TOWtO+hPDHIuA+Fzz161NK/l8HI7ZFNLEYLgk+tRBiTznA54rVq5z3JYo96EsvBzio0DwHBXjPHvUqzLuXDDC926VKt3Ax2Oycdx0paiKhuHWYqoJUHtSvcbVwy7STxkVM91brnaBjPUUedHIpBwRRfyAhRI5Op49Kkhggug0a7Fcf3jimvudl2cp/eoNmzfvFIODyMfrTYF2GyuI45IkJTCZOG6irOj3bP5dvbEBySSnd+OpzWWs0peSMSNhvvH1pVtysmFYqzDhgcVLgmnc'
'~$b64_merkez += 'd7HXRTZIEhG7v2Iqa0SRrw4GAcfOOuP6iuNTUbqKfLNubvu7muq8NXCXLuJGG5V+UZ5A7/hXNUpcquaQ1kb2zAIBIHt2oqUhlQcDHb6UVynWeUGEkADtSSROWBxTkYiPOfWm+aW4GTX1Z5WhJ5XPPvTEiIDZ6Gms0h7N+VL85BBVunHFADzFuwRwBSSR5bPalj3CP7rfTFMYuf4W/KgCRVBIBIBIOM0QwMzsgHAG7f8Awn6U+1iLKzFuSfu9xSXSCI5QYJUmuSpXcL2OmnQUrXHmxc4+ZOOnNdFBq1paCDzHKhCMnHWuJEjpEWLyc88np9KfBduts5DFpFYEFuapyqNWdgjGKd0ew+GPiBDo+o+ZAzeVIP3sbjCuP8fSvX9G8Rab4ghM2mXcc4XA'
'~$b64_merkez += 'dRwyE9iPWvmHw46T+F7uaciWZXfHzfPjtj0qpo3iHVtOvreP+1bm0iRyTKi5ZSejEHrj17DNcDoSd7dDu9sla/U+udxoBPtXm3gX4tWesXK6Pqvk280SCNLkuSty3TI9jXoTahYRuY3vbRXHVTMoI/DNc9nezWptpa6M3xqQPCGskkAC1avn1Z4/K++vbvX0hcXWk3cD29xc2M0Mo2vG8qlWHoea5i88LaAnjXS7ZdGsBbyWFw7RCIbWYMuDj2rqw9dU000c9alztMyfgs6vYauVbcPPTp/u16HNCtxE0bjKsMGodO0nTtIV002xt7NZTucQrtDH1NW9x7isKs+ebkbU48sUitDaeU5kaaaVyoQGRs4UdAKnxinbs9qCeOlZlDc1xfxkI/4Vvq/c'
'~$b64_merkez += '/u//AEMV2ufauL+Mak/DfV+cf6v/ANDFXT+JEz+FnzOvJwa77w/rzaT8N/E+6IzC5WK0C7sbN5PzfhiuARWz1zW1FqkMXg3VdOYOZrieBkI6AITnP516NRXSOGDsznEOBj2rvPguf+Lhad/wL+Rrg+ldX8MtUOk+M7C8WMSMrhNhOM7jj+tTUXusun8SPqvaKNoNPdCGI54NIFPpXnWO0Tbikx70/afSlCetFhkeKUU/ZRtAp2AbjNGwU7ikosAuBRkDtSZppPNOwiTd7UbqjzQT70AP3n2pPMqP8aTIoAlMlNMmeKYWFJuoGPLmuV8Za5eeF7vT9feeU6LFmDUYEi3bVPIl9iDgfjXSlqqarp1vrOnXGnXiq8FzGY2DjcFz0OPY8/hQmTJaaHhn'
'~$b64_merkez += 'xJ8Ra14n1CH7Ray22novm2kGNwKH/locZ5Nc5Bb/AGWEOxyOu01qQ3Os+Gprzw3MghFkzRmZVCyzxnoHPcEc4qjdyiSFljHzBeKUnaXKebPV3ZmzTJIPLQZOe/anJqc8KCOM+XsBGQeue1Vo5Rtye1VrjhtwAGe2etacqehle5M8olnLyEmTr7GpXmaNT5Kghhz61SlgYESB8kjgL606NZ2geePa4U4Kjkim4gW01GRGUByNv3f9mrUGoTRCTa33h655rCil+Yhm+b/aHStO0c4BLAsO6jrRKKEXbuSZNPgRe/LKO/uaZYWyyOCilpTwFAxn3qG6vnk2o7MfYd6nsPs6b3uBI0sQDRNvx+BFZ8rSKOjS8t7SIW8rMZsEyYHCj0+ta+lazcXSLtMs'
'~$b64_merkez += '4KgfMemK84fUWmmklDkFzk/4V2PgvUAlkUwBuYg+9c9Sm4LmW5pCdjebVvMIQAtuzyvNCzqylTyf5U6aKKJg0QChvvBagQIucKWByTWUZcyudMXdXJldmGAfl/vdhSoGwSR7YPeoiQVwASvYCnmTacdwKoZHcwi9XyJdyoG3FD91vQH1FebalptzDqt/jJMP72Rnj2AgnHyj0r0W5v4kU5AL+vXFYd9qsghkQspDZU5HUGumi2noZzSe5xsgMcecg5HWqoueCMdODWjLaxD5QzrGOmOaosoibYD97kNjnFdqRy2sRrPGEO85PtTVKyHcoA96uCCG5UpkepbHWs2SCW3Uh0YL2J9KpAu5aV1Q5UD0NOaSNs/KQR6VXgZnbYvIIyPeo3cjkevalyhY'
'~$b64_merkez += 'vR3ICIp4Aq6bmMICO9YzRvGw8z5SeQKEumRy3VemPWhwFyluW7BIHBIORT3mPlguRkngg1QcGUiToT2FLvKBUfGO1LlHYseeI2HGT7966Dw9rXky/Z44AZZOFKjlj6GsXSYJby5McVssrMpTMhwsZP8AF+FdhpXgaK1vTPPI10UCtGynHzd8+orKq4WakaQg3sa1he3E+2OS1lBBIZtvAI65HaitO3iNudmGYhepbJP40VwNJnUl3PIRnywAe5ojumgUqoBB/wA9aE+5zzzUMsiK7L5iHGCSDkfnX0Vf4TgoK8iUapPFJGnmKSwwFcf4VP8Abrn+7B+ZrJuk3SxOJCjL0+XOatBmAHI+lcM5T+ydqjDqWZLu8cgK0cY77QTn86gaXUs/8fKY/wB3'
'~$b64_merkez += 'pVO81MWx24y2OD2FUTq90AGO8K3QkcUR9s+qBqma7fbzk+fECepC8mpvMcxqsshZsY6VQs9R+1jY3DD8qtZ+bqOlZz9o9JFR5Vqhv2ZXXmWTFWEtNOCfPLd5PUKFqAhs9aNrYPIFVao/tC9xdC7b2ekQOdt1qSFyOECgVZls9HRyJLrUGfgk/Kf1rJ25HL0BcdGpcs/5x80f5TRaDSmG2O6v0PUOFXKmujbXdNnt44pQ7lcEuyLvY4xy3U1xyNhcZFQXFx9niL9T2HrRXoOST5rsdKsot+6dvHfaUpB+y7scjLY/lXQj4k3kDJPHI63EalUlIDlB3Az29q8Re9u92/eRn36VLZ6tdQTL5kpZc881jLBTf2jVYuO3KfW3w68cnxfasl0qpMqbo2Ck'
'~$b64_merkez += 'eeq8M3oMHjFdltHrXin7Pdvd3s1/evfgwQoYYrQ4yoY7i49vWvbEhYdT+tTOKi7IcW2rsAgP8Ro2AdzQ8kUI+eRV+p60gnixuV9w/wBnmpsyh21a4n4zqB8NNYYf9M//AEMV1x1K3ViG81fdkwPzrmviBbR+KvC97oVtc28El1txKz5C4OenWrgnzJkz2aPlZWx3qWSZRaGP+JmBzXo3/Cjb1jhdajZv9m0cj86U/s/eIJceXqFrt9WRlrvc49zjUJdjy0/WrWmyyQXsckbFXzwQcEHsa9Si/Zv1ply+u2EZ9DExq/pX7OVxDfwyaj4hgktlOZFt4mDn6E8VEqsLblKnO97Hr3hfU4NV8O6fdwzNMrwqrSHOSwGGzn3rTLDtWX4e0ODw1o9vpNrL'
'~$b64_merkez += 'LLDBna8n3jk55xWgTXC9ztRIWpu73qPd70hf3oAkLUhfFRZFISKLgSGSk8yoyw9aaZV6g0XESbmpcmoi/wAu4DI6mq5v4sthhkcEZ6UBcuFjSbqz21JFB5FVpdciTjcufSlcOZGwW96aX96wJvESRffcAHpmqreJlxnOM5AB6mi6Fzo6cuO5pplUd65M+Imkj+XcD0+hqP8At11QBi+fU96XML2iOsa5A71BJfYHauR/4SCSTIww96rTa3MMtlQo67jj9aOYlzON+LltY22vrqkF87X9yQJ7YY2ogHBz6/WuQGoWKQRyRi5a6OROrbRGPTZ3/OmaxdLNqFxKLj7X5kjFpNpG3ngZPX61l/IrgkHHvW6imtTz5yvJssy24Z1dSwQ9QahuD5UZXAzj'
'~$b64_merkez += 'jPeknvNwAAIJ7VDD5kzF27dzV2tuZ3LEUTtD8/DEdB1AqSIfZyTG+04+6OlV2Zlfgk55yKn8yJo2w2HHUdyalsVmV5Rulb+Jm5J96u22yAo4Ulsg/wCTUFvcMsZLKGIPQYp7So5OG+Q9vSh6gWJbVmm+1M/7l2JBHUe1QahdbcwwqwX+JyOtS2k7QAxuyshOdrHqPaoJ1SUkIW2ZzUxTvqO5nFZSMgbV7e9df4ZkawtkaQ4OfwFc/wCW4UMFyvT2pM3Hl5DnaO2adSPMrDUj0GLxAxmSKQ2+1n2h1fPH+Na+UlGQCCD1PFeVwSZyBGxfrgD+VaK69qWlzdzKvWK4z0xxmsHQdrI2jWtuehFyBgLn0qPIJwcBu/vVTSNYtNYtSbdgWXHmqcqd2Oce'
'~$b64_merkez += '2auBgDhUIz36msGrOx0J31RVuLOOVScHd7DrWVPoDStuWRQD1U5JWujj3ZGG4zk5FEqsDuXBU/3RzWkZuOwnFM5efwwqHKzbkPJz1H0rNv8AwxsTzdzPzxhTkD3ruGEZAwD83YU0xB8HkgdST/StI159SXTTPPRpswjOyGVgPRDhqUaXJc2z5g8wHgqc/L716BkADZ1HYGlMCOoZPl9QB1rT6y+xPsUecLpU8CrI0TbTkqdmCg/pTVsGkk+SHOR1A6139zpttcsxldgx9DwfrTbfRbaDDL8w7jNafWVYXsjhl0h1d5vIMhxjd1x747U+TRcWzedEBkgAYwSPUV6BFZ21tnaFTPp60nkI6t8qspznPrUvEvsP2SPPoPCcm0ygmSPjBBwfpirMfg/z'
'~$b64_merkez += 'XDbGAxjB5ru7eKAcKqDHJAqzHJD0XGD3qXiWP2SOYt/DG4ruDIB0CAY/H1rSt7J7dTH9qfaDkEdh71sb1D7QM4OPrUgjAJwoGeOlYyqN7lqCKkEmyLaZCxHPPXFFXRGNwwoz7Cisy1FvY8pi8L6qB/qOc+9V5PCWrW7m4WwMoQEiNQSWPsMc10UfxA8RRH/j/l/ACrafErxAy4a/uMD3H+Fe5KpzHDBRjseVXD3dtcSxyQSxSBsMrIQQfSoPtk4P32yPXrXqlz42vrw4uNlww6F1GfzxXI65pVvqt6LtGW3dvvhBkMahpdTTnOVdy7FmwzH1549RTdhHdto/g7ite50G4glhML+ep+VjtxtH+FSnSnsZH8mKS4Zo8K6Hbtb1/wDrU0K5hI5gbKtt'
'~$b64_merkez += '71P9ouTh1aTH+6ea6jwvFbWUV0dS0e3u5JSPJacZ8vHX5e+a7NfiRc2flpZ6DpnlRKEUNbhgAOwpNX6FKS7nkpvbnPWUf8BNKLi9YcLOfpGx/pXrMvxT1KddreH9GJ9RagEUkfj3Xre0FzEz28cjFVCqoBI7Dilyrsg5/M8kL3PUxXP/AH7b/CmmaUdfMB9Npr2C1+K/iq2bIeGT/ZljVv6USfEHVruRpJNE0NpAMsTaDP409VuF4njpuGXBZnX6gipJ45oH2zxspxnDc/jXq+p63d+ItOkim0LRpLdBl2jtQDGSMbhjvjvXJaX4Lhunkm2y3FvAAZcSY2g8DJp3QPyOWntJrVIXnjljW4j81C4wHTsQe4qw2h6kbuCxWwna6uEEsEIXLSoQSGX2'
'~$b64_merkez += 'wD+VdNa6L4tDwyw6Qmr21tEYIDKokSKIk4XBI6V03gT4eeItO8QWuu3/AJSvZ/PAjTFSh7fgMniolUS1uNRubP7Omi67bSX2uR6YZLGWP7OjTSeVubOTtB6gV7g9helg8L21sSOVdS/P1zWHaeJLy3CCe4s2VQcxIuMn6itBPFsH2dZZYnUnjC85+lcM6t3c64JRVrl4WF9Lxd3y7eg8hNpB/HNINEGfnv72Rf7rMMH8hVdtetuCT5h4yMcL+HrT5tdgXZMCxXuR0ANR7Rl6E50LTmOWtgzerMT/AFqxFY2sC7Y7eJQP9kVX/tq3KBlcEHkGoItUT7SzyOORwPSjnYaGqMKMDCj0xSHPYE+1UZNdtMoqufnO0gjke9NbxBaQkI5LZHyv2+lK47ov'
'~$b64_merkez += '4PQik2MRwD9KxJvFCzT+RajMgYDOOGHenSeJoIp/JAZ1ztaQ9j7UXFzGuwYHGOfSgxuf4fesq68Tw20ojEZkKnDbj0FJceJIEgEke9i5+7nGPai4XRqGNx/D+NNKP75rKtvEH2lGD7lOMhBySKWPxDbyHaHK46sRjBoDmNNYid5dsKv86jQZYozAHsc1lSeIUSJ1hJkYtkkrgVUS9kuZi4nZHx9zHA/GkJs1vtA8wIT1zgHg8UwXGfkbBGTnPasn7VPcMVkUk5wT6fjUdxctEzAxzbBwCpouK5qpfmPKAna2eTWVqcLSypLC27aNpCnr71n3Et5Pl4GQR9doOPqagS8u4E5H3umeaVybiXImjuG3Sk55IPb2qCaOSRdyygBjgZGeBUjyzS43gSYP'
'~$b64_merkez += 'O7tUZMjuBxtBzjHAzRckikt2cIWYOynj5akmtyEWRl3kHIA6ikgUruLyB1BwCwxR5zi6KEMA3AZh0pMCqkgWUkbgW4xTJZwADubhu54qWW5JJO0ZUkDioHm+cZCkjrkfyouJieduR9zAgcnnGK4Xxf4lju3SxsLoyW4XdMy9GPYA9xXXarBNf2rwW92bORhguEyT7f8A16831extdCtzBcSGbVgwfEDYjtl7E+pNa0opsxqN2sig0xYbUXgdAaj8tuMvx1NQNeO4Zm5ZjknufekaUOvORjniunlOexOPLdiVBGOhPepYGUN+8UntxVRrlCMqecYp8dwDt2kk9wKHFkk18h3B4sjPP0pIJFO0McuevFPLCZcOdn1qKRHUEBhj1qbdBpk8siAbEyGz'
'~$b64_merkez += '1FCqoQkn5u9MEqbUKjPqasbI2TcMZ70WsiGMyEgJDBvbvUYdgPmZQOw9aeZo0Q4OD2wM4qJJI5JA0pRlBOTj+lNIZp2M++J7aULtcZU91PaoIY3dhG3Td26/jUM0ShVMfC9qtxzKzxuPk5BwOxqLW1AaGa3mEskchjjkCEpwc9hntXbSaXaa1YQSXMLIzL/y0+9npn3+tYUNwum3YvowkgI2SIwyCO/4+9djaXUN/bRXNq++NhwAKxqSvY6KMU1ZnOWfhObT3aW2vGjmDYjZjuXZ3DDvXSBN6DPUDll6VPkhQwTluCfSmxMShVVUHPK1m3zbm8YqKsiMxnJJYgD1PBFCoyncpbZ0p+8JlMAN2x3prB0GHxjr1zU2KJYY8oCSQT+lL5CqdxJbI6mo'
'~$b64_merkez += 'optykKTkdhTml/d4Zip/UUAIbYg/KxA9xTQNr7BgN7VOjJHEuXZs9DSwskgymT65607AQGOR2P7sZ9SMA04QSsOdqe/WrQUH2p2PemBV+zMDyy59hQ1s5kDKq+59PwqztPY5qRI5G5CE0agot7FZbVQ+4bue3apPKXIJUcdMDpVxbVj1P5VPHagcgL+NVyNm8aEmZ8diWYMikfXoauR6eMDzCSfarBRx6Uo3DqapQRvGhFbglsijAFFOyaKuyN1oeDENnnj2pYzhuSfxroj4F1DZGYLmGYscORx5f19azrnR57K7htZEkdpuUYKR5g9ge/tXUqsXsz59wa6GvpPgwzwNPczI8cqbotmRz2P0pYvANwFLT3sQOeNoPSt3wuZE09bc212GQ/8ALY4x'
'~$b64_merkez += '7D2rfDsCY2Tr69BXBKvUUnqbqnFo8v1Xw9eaXP5RSSRSNysqE8fhWe1tOmFaN0br8wIJ/OvXRuRsKCPqaiubSC8DLOqzKRg5Xn8+1XHGNboToroeRnIOMHI6805sCMNznOOK7vUfA9pcjfYlrdzwQ2SGH881z83hDVbd3VbYuoOAynqPWuqFeE+pk6bQySDTpdMgkiiYSzAguG5QjsR710dlHpOpafZaZOqyS7PMRFbaR269q5P+xdRhJZbK5DZyMIcV03hbQNsP2ufzUlL7mjKYI9Ov9KyrWUb3Lhq9h+m+DLNN9vegTXCsTujkICjsPrVhvDL23iCDUkaNbRAFMZyWfjBz9a0WN5EZSpgZc5XCnzCPerwcrGu7dlhzxXNKtPe5qoI56PwhCtzL'
'~$b64_merkez += 'Jb313B55O5IxgbT/AA/Sp7XwnpkUMkSrNtfG8byobB71txnapYHHHUnmmlhICxJC47d6TrT7j5F2Kkdt9gthFYRxAqR8sjHB/EVRg0fWW1GS7l1RQjvuESOSFHp9K2NwZwGLKB7cUuEOfmIyeCP5Uo1GgcUx5YQb1Rc7juYZzzUiXDxNuUqox97/AAqH5FUqZCykYOe1MRYlTOQSDwM8GpuUW47qTzDKTyBncpqZpn+V/Ncjr5Z7is6JYACMkNnjaalMigAEknsW4p3A0obhkVmVwo5OM5GfpThK05Bd2YAdjWUP3UbAudxPU9BT47l4x8rAoTjj1p3Hcvm4WMttfkDAJPNNa4MZyCXB6ZFUPtTu+1Qrk+tTpOjSKzEKVOAAeKLiuWY5wysdx3AZ'
'~$b64_merkez += '2gU1Jg86EhvKHBGSeaczsDlFGSOSP500MqHHOQMkjvQMtteAOVkt1L9AcZyKRIxs3opKt/DnnNQJOAzYY7R1zSmbG1lbK5P4YoAtyFm2twFXg8/oKQEsVwgYdCSen1qtJICCAQQwyFzzU0cyoixkHJGOBnNNDLDuI12htvrgcVIWHlrIAccZC8ZqqJDCQoIxjnPNO+1Lu+Rw2eo/woAlUkt5hIHXGDyfrSNIJB8rHp3qIsA4OFQjoCaGBP3MKP4gKYEBQ/eEwAH8CelRqN6kqwPPJcdPpUrDDEJtAHBPpSSRnaqM+4ep44oEU5EmV1aNCR1JJzmlRWlikHIJGSMYGfarI6ES5HPy89aG4cIo9888fWlYDN8i5nBKuCqjcVPWpPInKIrq7BgGUela'
'~$b64_merkez += 'EkBOHDKZAeg4/nSY2p57Pl1H3T1xTUQsZsmnSRRq7g72yCAQadLpUkKJKHbBUFlbHFVpNbnuZw9gkc3lo5dXONpxwCPc1n3viWd5bPTrW323MuVmD5Pk++R1FWqTZLkkaUsXlxmR3KAAnLnHFcDq/iDT7qG6dbSNJnjw0sqffOeAfUVFrOo3P224ga5dwkhADHjFZz/MAGX5epBGRXXSw6WrOedS+iOYmkVzn5QTzxwKYSHTC9u9dL/Z8HklQiKGB6DkZqlJ4eX92Irg7Qfn3DqPateQyMhI1KnmkXdC+Tn6A1uDRYY0mC5Lsfk9FFK2jxNbeXubzAdxfufQU+RiaM2OcNyecU8PHKRv4wagmsZoXt0lUxlkZmxzyOlQq082myX29AsbCMpj5mz3'
'~$b64_merkez += 'qPZsOQ0WSOP5gfwqATbpNqE57irc1g+Y8OWQpyT24qi8M0EpwCN3NTytbi5bFiRtqAmPn1FLH5Mq5C5brwarvctIVjyAxwDVltK+XakrRlW6+v0pqLsKxWIe4cMpb5DkDNSi5lQHI245qWKAQk/aWKgnCugyD/hUOoweU4mSQmNyBg9V/wDrU+TuOxeOpNLAit8xH3h9K7vwcBdaM1xFatbl5DjLZRiOpUdh7V5/PptzpsgMiiRMKMr0OehruPBGpW1ppbpMGhDy4RuWDev05rlqpKOhrSdpWZ0YtnOS0gGT0HSo1inEuf3WT78mpE1K3YurMHEfV1OR+lPiRZJPND7QeR61xSrRitTo5kMENymRGykHnntUscJZMyqCwrFdb6OKaczssckoXbn7'
'~$b64_merkez += '3Pb0rWiu0BL+YTHz8p67h6U1ViwUkStAGI4KnHGKPJRsjAJ7sKal6rxndnHXGeQan06WK680BAu0Bic9Kz9vZNtCVRXIRbohAOS3JGaePLiZE3AF+FHc0y7uHt59g74wR/WqsMrX9zGWO2RMiMoMADvkmhVbu4KavY0goJx/Sp47dXxl/wAqsSm2srTz5G/dKB8w5z70tusc4ZlA2gjaR3GM12JJO3U9CNKCdnuOjgRB0H161MqL6Co3jSNC5faq8kk8AUL8yh433KeQR0Iq0bJpaIl2KO1OUCocyDrSiVh1Q/WmMmIpMCovPHoR9aUSg9xQBJ8vtRTQwPpRQBiokZJLICR0IGMU1447uQFnfdGc/Nj5aezIMsF3vjoOpHtTkZXYfKBtB5+tcJ5h'
'~$b64_merkez += 'DFbiCfd9ok/ecneeOKklw5BUswOec9KdLvkjx8rduehodCBudgxPYCncBoQEE9FxwQeaUrjgFvoRRFE4HzOenC9xSKjpkO3mYHDdKQDgCylkJwOATTlDrGgDFj3JNRyJM+PLbYgHQ8lqk5jUhlwvZs0wGRgxq2x3bcckn+VOJ8xisjnco4I4psbHLeaVOOmBio5723tAq3DhfO4UH+KgBz7zgKoKHqc8inO6xKqkEhRgHOSaXchjG1RtPO30pGRChRCDn155oAI1QKCfmZuwOaWNFyXDH/dPSq8kkUckccj7ZW6AcZq020RCUttwcMPSpckmkK41mPyxggtjdgjrTCVVS0h2n0HQVaWzeRJWLfMg3KB3/wDrVWVxwi859ulEJxle3QExVQSD1x1P'
'~$b64_merkez += 'ekgkVpSoKtjkgCo5ZgmCGCnpz3NPQrzhgG9F9frVoYqp5jsjgOGP3hwBTpVEJCrGpjOAcnkUkcZViRlmIyRVmPS71ljmj2MkmSNx6fX0qZVIw+J2ArRETElX/dr1GM0iowYHbuycjjjFEjyRySKq52/eTFCysAMyAD+FfSrTT2EWJJREAVjBz2A5qQiPAyqnPIHeqguCSCpDMMgnpilV3wMZ+c555x/9amMuBFZ9zgrjgjPBpZYAykDeuOcq3NVSDvLZXIIyR2qQXe9gSojyfvN0poLlswgRELjJGNx/rS26BY13fMe5NVknXP39yMflBGAakXHmH95hSvpw30+lAyZGRnBbaH6L7CnxROCWcg7QSAP4R61AFQkFCRg9x971qQTPGSyqq7jyrdcU'
'~$b64_merkez += '0A5YWlIYSMqEZ+tOjtWjAVWTYOgxzT5JAUBQqCfmoE7PguMA9cd//rUwHNvU8Rqx7EmmIyqX5+dBjn9Kf5uM7sE9selI80CoWbGD+R+tACQ7mIMqhM84HIPFOmijudgJUqffBFPV4oo/kcBWPbkClC2+8ysoAPQnr9KbGQxW8SjYshOOimkMMPls4Yhj8uT29qtm2QbSrAYw2fakkhjSNd4LgnAwMk5pAZv2VsYMjEg4BBxuzTHtyrAOxWPPD55Y1qNEHdFw3BGMHhajZQ53RrvRWwQ3HPtQKxmC08piQF+b72xOSPeozZSK5bEfpu24J/GtbyTCp27uTk881HIgWQMxLMeFA5HtTCxkf2SQgAhgBAwAyBv1rn/FHhy6nnRkgAtwi5dR90967NWS'
'~$b64_merkez += '4Zhv2snXaeDUkggdfndmGMMDVxk4u5LimrHi2oWTW87xxyb0B4O0ioY432EcKx717PNpVnOnltbqwPPCiqx8K6OEYnTkJHA2jmuqOJVtUYug7nkUUci5JUbu3PWnrEzH5hXqE3grTJRjy3T6Hmq0fgCxRyWlkZPTvVrEwJdGR5peadHepskyDnIYHBFUR4YtgColmwTkru4r2CPwLpKNnZM3sz1L/wAIRo7dYpF+jUfWYD9jI8mXTgCo3uwHYmln06K45fdgdAOleqHwFo56C4B/36ij+H9lHPvWR3T+41P6xTF7GR5cul26rhUwPUdaX7Eo/jc/jXrn/CI6QrbjaoT6E8UyTw9oJbBtYARxxU/WY9ilhpM8pNsrDaQ3ToB1qlfILNzHNbtKjDhg'
'~$b64_merkez += 'fumvXLu30zRrOSe108TzAfLCuNzfn2rye8v3uZJTKUVXJ/d+nNZ1K/NoloRUpOnuR22qSRwSWx+aBwV2SDOPfNX9Hv0toJkaVVG7cwbnA9hWfJADGHXGO+KhlTCCVDg/db3Fc8kpKxidToV7LFO8xhJhkOCAMAj1xXQy6kqfMhG0DjHauHGpsLUQx7oigGMd/WtCaz1DUdORrGREEgO8O2OPY1zzpxb5mV0LWo+KbW9Bt/tE0DRPlTGN6yD39KZP4pa5WJQiqUJBdRjK/T1rmdMtmXVora5RkDHDjoRV+UxRTzIcbUJxnqRVSpQWiBNm/qettZ2UVy1s7LINscquMHHr71t6NqGn/wBmR6kLrKSjDxd815tM8t2I43O2Itlc1pCZbaNbRcRqRuye'
'~$b64_merkez += 'N/0qZUE0o9R83U7q11gaskjLFtBchT6AdPrSPbytcPHFJtWXh16CsHRtStoLXGGUxqxkK8sfpV6LXrRrcv5p38ghuCDXPKk4yfKh8xrRxQ21rKDM8srDZkNlNoOcgU0eKoNHszKUNwsjARLGfvEdee1cze6hb3RjtllfywRuVPuuv/66XxJtFvZiA7SCcL3UY604RlGaZoqzi7xNy48Qz6hGWlYRRcHy16fj6mtfTNZuNSnWCxiAtoRh5pRy3uAOlcRplr9siBabK55xXa2EMOlJbyxBAsh2ySM+cL7CuiErSd2b0JylK8n6nQ496Tn1piSJIiujhlYZUjuKUsM/erqueoKVzSeWvcUo9jR+NMBvlr64opxYL94jiikFzIbbH85+VV7AZNCFJsyD'
'~$b64_merkez += 'jPBxwDQY9sm8ucfpQ7jIQMDuHbrXCeYIshaQFQNhGCKeRtcEsRuPbpSKxXjIG3jFIQxUkNhuuD/OkA8XDAAugUk4AXnPuaA6+YAcZ7e9QllCqrljjGWXgU+TAIGDnP3hzTAm3HJIPHpigOQ+f4T2HWo1cDgY6ckHrSGQYP8A6CRyaAHOUOSydevFUNXUTIiGBZTyylmIIIHQGrQubcOwknjTC7iHOMD1rN1nV7O4sgtldRn92zTqvzbk9Qe2Kjn97lIlJbM5m81++0lHEEiMyuI2VhvCe1atp42sJURri5htJZRgqxJGRXIajNCgc6fPmGcYcEc5FT+F1sprmW2vkgAmUhXkHRvQHtWij7pze1a2O+S2i8Q20d1ZXsMsqghAj8vj2PINU7fWZT5s'
'~$b64_merkez += 'M7hip+YY6EevvXHX1jFYm0udKka3HzRyMJMkMGxn1HFWbK8e3Rox85ZslyeD71lKm3re4c93c762vjevKqOEd1UZPoOtOuvs9rv/ANIlkJyyqBjA74rH03U43w2NjIMc0uos3kCRHwiZIyecntXOoyUuyL5tNDUuZYd8e5tsG3DYXJz60y28hZ0jhO6OQ8HrnH9a5qLWPLjJFwmScMWOQB0PFdHp1rAUjnguo5HI4yeD9KUrxWoc1zRt91lclowWcDJLdx6VdjvSqKYkPll9oxyM1mXE5kt3ikOyZOQf7wp+l6ssVukagBenNZ2cld6g2+ot7J5128u/YqDyymOtQbVdQVwcHituQ200LMYg8jdwOprEe2ia4KIhVs9CSMH6Vth6z+FrY0i9BJCg'
'~$b64_merkez += '+8csT6UpcZ5wB2AqOZ1CJvdRsY59/pQQs7bkJO4EbB3967jQkWRiwKso29cjrTCxdWO8tzgIOKaSwlACPkgAZHAoURNneCGUZB6AtTAswNtADhAynIPpUxdXjUEDKng5xVPzJViMrKeeBg1H5jeVwQXOeQelAXNINliv7xge46D3qRbnewG1nPrVSC6MmFwSygbl9qkilYOxbCs5+UGmNMnBbJAIx+tS+aF25dsE9KrpIcrFJtLk5JXtT2fDE7uR0xzTAmaZycrF1xlvb2pXjMq8LnnksaqhpJBhSvIzkVJvkeMCPcGTj0poLlmMOkKp5YUhu3P5VP5bO4DPvXOW3Dqe1V4S7YYMSGH3em01bGSB64qhixxyRjBlLqM/LjrTsSbQq8MeSw/hoAPe'
'~$b64_merkez += 'ngE9KQwiVwpWVgwHTj9aPLJKHGNpzwcUm9VPLDPuaR7hF6sPzoGkSNbqzCQglhx+FMa1Quz5ZSw2kA8YqP7ZHjhs03+0Fz91jTsy1Tk+gps5Gm3b/kPUAYqRbdIwML04FQNqL7sqgx/tGo3v53GE2ofWizKVGRaa2Vn3Et0xgHFLJC7IQrFT/eqn9puccyj8qrSLOSSJ3596fKyvYPqaigBcNIrN65AphngU4MozWTsdTyAadz2OKLFKgurND7ZFyArn+Rpn2t8/6tfzqqDinbqaRapRRN9omPdR+FMZpCf9c34U3dxRmqsUoRWyG+QCcsSSeuay9Q1I6fJNE1t58gQyRJEeWQDktn37DJrW5qpq1tdXNjIbAhb+JS9u+wMQ2Ogz0z0osEr20PMv'
'~$b64_merkez += 'FNnqGFv7qzmtoyg5kn3nnpjPOKwbK0jlBaQOe/tXa6hcpE8eoyRnUpriD/j7nQ7IWPylAv3eCDiufhCJDtUAAc4PrUSlbQ8SrG0imXSzHyKCO4bnNVjIZWYDaN3OAOKW+ZSdpbBJoVgYwkY5HU1oo9jB6DiSh2sAUx94etXLfWmj0+SylV2IBVCBxjtVOURxouSdxNV7yQozBW+U4yPWoaT0YIsSTyCRDDgkDqOoqujpNN+9k5zkr61DFdHf8pxn1pg/fXOIl3Yx+HvV+g0a5uUkk52qFxgDpUJvn/1bqzouQn+zVKVxDK5AJQfKW7ZojvImQszc9QKlQW4E63rKWwxxnoOlWIJixzjdnrWYjfaPmxs5xgd60LfYigIxOe3aqvcmyJ7F2nvGCybS'
'~$b64_merkez += 'OEJ6fjUsqT/byly5c5C7wcjHtVyzjjaF5ZVjXahVeB1xxWbDcQWxVhJKLkKcBwDGDWV7t2GjqrK4iS0ubMMDwCCFwRTbjVpJILSADZ+8A398dKwDqUlpOGJ81JFznuD9e9Miv/tAUH+FwevvWHstbs1T1PXolFtHFbRuZNqhd3Y1I4lGQAMVwc/ix7x10nS0YTSsIxMD90dyvuK7jTYQsCwl5H2qBvY8tjuacarUrT0vsehRxd3Zib2TllcfQ09JncHYjHtzVkoF54z0xTeB9a6Lmzr9kUrltSH+qit3B7M5BopLjWbO1k2TSsh6fMhx+dFWlLsYOs77kbSLzn5kUZGKACELBcMe4plm51GxtriGaNo5YwxdBwT3A/GpksWDsWlLIeijgiuGxA19'
'~$b64_merkez += 'pXjnn73vUTEEr+8CyZ+XPNWIrNo5t7S5QdFA/nUxgG3AAPOckUwKYkKs4dXJAweODVhFZ0BbCnofTNK9oJHDmSTg5xng0siCCJ5NjsF+cqgyx+g9aAKxjRpNruGA5HasbxczxaZG0cxjl8wbGBxgjn8qXUtbVJEVNNmgaRQYnn+Qk+hWua8S6tNdRKlyzbhyqJ90Ecc01vYynNWsV9Q16W9EDXLEThDDLlf9Zk5B9h2xWKbyW1LxWzBVlBjIHAwetS3k7zoAIt3lqOo61kyRSlkflVY4wT0reEEcrbbNW3tGuFMKFEm6hpHAUj0z2NULhxHcNbuyh1ODg5B+hpsl00Q3H5gDg+lQyzpctvAwQOlVGNmIuW10UbayH05GKupceSTznPPNYRmnkGw7'
'~$b64_merkez += '9uauL88YwuD0yaOVITRtW+stbkyfeAHIz1qSfxmHIja1c24xxnBz3zWOLVyp2NkL1zRFMikho1dl+9u71DjF7oadixdJ/bMn+jyRwIoyPmqxpuoXVvbLZSSGRVchPL+8o749qzGht3ZWsWeOUZ3xyHg/Q1bsrIzgmK/8i/Uf8e8q7Bg+jfSm0rWHc6z+25ZbREDhQg4ZvvNWY/iJh/o8spMY+dyo/wDHafpug328tf7TEg3KkTbvMPpV6/vLayCibTSrSDC705Nc1oRdlqUpGronxF09XEMyyR5/5agZGa249S+3CSWJ4ZyxyrK4BAx3rk7XwiuqWi3JtTbSbiDHjBx2JFQQ+FJ9OmZ4ruaMZzhulYVKdOV+V2ZSk0d0DDPCSygBf74x9cVJG9qy'
'~$b64_merkez += 'kxcFOrYx/kVh6exmh4nUn7rc02e8+xW81shyxbJfP8P900czlLV7Ginc6IxhtuRkDmqdyYHkSJT5hAOUUjCj1J7VRu9YmuIofIJgRhkt3+n0qJDGqGKJvLSTiUnk/hW0qmtkat9EbKW1vNboikSRDkEHrTJNGtnTYqtFzkMp5pkdyGjMYLJAq7cjqauQkNGpCttxxnrWsGpbM2p01PZiWlnHZpgMznn5m61P8nBwuRSqo9KeAPStFA3WHXcgdYzx05zxURt8PuiPl5+8cZzV3A9BRnjFUoFfV4lWWIs/yKyrgZK9c1EIrobQJFz3yM5rQBFAIHanyIfsIditE8sAwqKc9c560+Se6b7jBPoKn49KQjNCiV7KPYrfbLhfldifcCnJLu53nP1qYqD2'
'~$b64_merkez += 'prQo3bFPlKUUtkJgN1zn1pQgqMwsv3W/OkEjJ98H8KCiwAPajaKjSZX6Gn7qq4xdq03bS76M0CYhFJinUmKLCG7RRsHpTsUUWAjMIPtTPLK9GzU2D7UYoaFYi3Feq0m/8KlpjKD2qQsKHP1rnvF/h+/1+KL7FqMtq0OT5QJUSHHqO/6Vu7cHAY1ha5r+lQ2z21xfyrvOxjb/AH09fpTuZ1bcrUjiL60udGtVslupruxV/nZcmKOY9s9zWTJdLG/lsvJORzWpq/iCTU7L+zrWIW+mxnMaIcM/oWPc965xyqguGaSQ9fap5bs8WpJX0ZbuVW4UlR2/WqfmtCgx+NSQ3WMxkLjqc8Ypk8bMuFA68+taRTTsZJXHyTgIWYjaBn1Oaa22SBNseWbv0xUV'
'~$b64_merkez += 'tbvcTbXYgDv2qzHCITK2N7joM9amyvoU7JFM20vl7wo+TtntVuzaKPlkPTkd6SeUCHO0I2Pu5zVW3Ek0pRmwBycd6qxJbmmCTwz3BTyd+I4B39z/APXqfULeO4tyLWFPNds5HFQvEokLBBz69aQgJEUEpHqBU26g2ZrrPbuEdVDIeSpz+FW7S4y3I+96Uh8i3clHDBuzDJqxZRxb1Y8AH7zVV0DNrTbeCaGSS4Z0jUZ47VkzYu9RZbPdcqfukrtJGPStmbUI9ICSwJHNER8ykdT7GopILOWcXttmONhlkU/6t/SudNrUrQngs1tbW7S72R3CxeWife5bv+FczetHasLeCRyw4kY9M+grS1LVwgKWqsZDwZDzj/69YdylxOxeViWPUn0960pxe7Hp'
'~$b64_merkez += '0N/wpYvql4ZFk8pLccPnq3pXpmk6RCiZlkmkDLgqZCMH1FeeaBeQ2UGyElkhGZGI4yeuD3rprbxZAs6p5kuzHzMedo9qwnrU1LptLc7OWfau1QSFwFHrVN757eXcwZUcYx23evrVSz8Q6dcKxFxsHUGQY49qqalPZyyeaiF/kLBlfG4DuK6Y2bOjm00KN/4iN2r20sasVTdvHzAg+vpRWUbq2kuGWFWWFIRkleWA7Y780V1wslsYyd92aPws1drizuNNlfIt8PGzNztP8IHtXeAJjrXg/hHWTo3iC1uWkEce/ZIxGcIete94DAEH5SMg+x6Vx1qS5r9z0MPTjOOpGrKWKbHwuPm7H6U4HHY08A9MilFZ+zR0LDxIyMngGgI3YGph0o3Y70/ZRD6v'
'~$b64_merkez += 'A4H4gWk0BhvFifZG2GlY5JJ5AHsMVxt1qEl5fPcBTC8i4Y5zuOOT+NeueJLjT49Jnt9Tk2w3ClAATlj26dOcc14q8s9sJITtVkYqxzuwafKkeZjKShK8eonnG3l2+cGJApz3a79oG4k/eA4FV0kVTtcIT6460jqFZXG4EnoB0osjluTTBSTGVznqMdqjEEQ4VOfWl3vKdp4yeT61MXjRVUuN4702iLkYjdcHcSParLCMRqX+bd/DnB+tUJJNzhV3FscMOOakaVCF8wBj0A707MDXW2LQI0UacdWPU12EHhXSruaK/YIYDEB5KcAtjqa4fTpzbyFQD5Z4IPaurttW22gWMBNvVa5Kyd7RZUdiPxF4Yh/cf2bFBDFbRkyGQ8sc+vc1yU5uJlDFTII/'
'~$b64_merkez += '4j95foa6271qJrR0lXcrDnJrkNQ1Y3H7q2i2RJ7daujzWs9QdtzpNG8Q/wBmeTEZftsbjnaPnQ+mP61Y1jxRrdtcRyQR2sMDj5fk8znvyeh9q5WwmMMiuN0YBDeYPvL7j3qR7qW5SUTyu/mtnLHHP9403QjzXsJS0sbd7481S4sRGyLBcg83EXBK+gHb61kr4s1B7eW2uLmWQyNuLu2WAx90elUJYpV4EgYA8j0HtUMlosMwk3FkI3AHr7VcaUF0C7PQvDcMNpo637xqzT53ZPG0dsUs8plctFlY2HzqeQF/xrk7TUZ5YHaWRm/uxg4UfhXR2crXUUEG7YJVy7j0rjnBxlzM0T0sW7y7ZbNXEjgMSOOm3sKtaaf7Shht0kUSSEjd6kf/AFqxdYF5'
'~$b64_merkez += 'b3TxqF8hzkKB0FM8IXzDxPaxyMqKznO44A4pwpqVi6eslFneRaTMsIxNsYeq5q3bxi2UqATuOST3NWIbmK5UmGRXAODg0/ZnrXXClGOqPWp0YQ1iNU55pwammMjkUwvt61psbE2c0YzUYYHvTg3vRcY8LS4poNLmncLi4pKKKaKCiiigAprAHtTqXIpXJIDbq3I4NN8uVOhBHvVnIpCRSAr+eV+8pFSJIrdDSsQw5AqB4x1Xg07iLO5aMj3qnvmQ8kMKet2B94EUuYdizxSGoRcK3SnGTjoarmEP4o7VA0xDdMComvNj4YE+gHrSckQ6kV1LZOKaWzVSeaRiMHAAy3FNe7bCCFC+evbFTcz+sRQup6na6ZAHurqK28zKo78/N9O9eR+LdUW51SSC'
'~$b64_merkez += '3ulureMhllUY8xyOWP8AIe1bHirTNf1bV3nNocFT5cQbKxopxnJ4BPXFcSYdsrCYncCQVHPNaRszz8TiHP3baFuGcQp8wye/zcVLcFWjDgogPQk81US2UfdVgR1BNI8QUgnkn9KfKt0cT1I7hGiIdvnLdBVu3lZlOcgnncfSoJiMjzm3PjOOnFOkkJKgEDA7HqKd7qw72Rb3GKLDEEg9cdaqS6gUOR29qged3+45IqMRO+NzDr0xTSsQlct2x80GZzx2FKreVyFp4VjsCAYAzUcsgjYq4z6kdqhspEgmEuNzhT0OOtPMT7dsULvj+LtWdHIyTsgIHpmtCG5mVCpVTn0JHFTJWBokihQSBntxu9+3vU4MFo27y8c8N1GarPclIy3zsB+OKqkeY3mo'
'~$b64_merkez += 'xZRyQT0NK19GLYvX9/PdhSdu30VcVNbySWkIEZEiyHLKw4HrVESsMFWyPSpld5lIBGepp8tlZhfsW5reOFfPtCDEeqH+GsqRGmf5R07+lWSsyEFjjPoetAdYsfMoHf3px0ExlvGVVkg/eOOducVGlzLC7CZWyCeR2NWEniY5ART/ACpWCyNuZgu/+I9PrR11Q12JI70x4dZAQw5b+hFaOn3lpNOI7xCVZSoYNgc/yNRp4WmiQPutriKUgfu2/Hr2q7L4Sge3ikgaaMKDvA5aRu2M9BU3V9DWMJLY27fSLKaQsDlNoCYb7tFYlnba1o1ySLb7RGRl3RuGH496KHKXc2TXVH//2Q=='
'~$b64_sahne = ''
'~$b64_sahne += '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLCgkKyEkJST/2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCAD6AwIDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW'
'~$b64_sahne += 'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq'
'~$b64_sahne += '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD1G3u0niDkbDjJBPSp9uaq2KBrO3m3HlArMOxHGf6VZWMq20Hy2PPAyrfhXoNHOthwFGKVjsPzjA/vDkf/AFqeFyMjkVJRHtoxUmyjbSCxHtzRsqTZRtoCxHto21Lso2UBYi20bam20bR6UXHYh20oWpdg9KNlK4WItoo2D0qXZRsouFiHZS7fapdgpdopXCxFtHpSbfaptlGylzBYi2Ubal2UbKOYfKRbaAuKptrdnFrP9ky+ZFOUDo7jCPnsp7n/APV1rS2Y7UrhYwfFceozaHcQaU6xXEqlDM3SFMEs31wMDrya+e9O0WS/US7jFATwQMk+wr6euIPNt5Y8Y3oy59MgivDY4BCmxYTGqnuetVCjGpK8'
'~$b64_sahne += 'uhhWk4rQ53UdCs7C3M2+Zm+6uWxg+vSsnTvD11rJSco6W7E4cjPr09ea7W5s47sKkqllz93PWpordYEVI4WRFGAFPQVpLBp1e0TGNZqPmeZ63Yx2OoyW8IcJGAMsMEnHJ/OrGki4VVcDdFuwSDkqfQ+ma3PGthGrQ3eSpc7Ch/iODz+AwK9H+Ffw8gfRYNS1bTvJkkw0QWU4uoiQytIvI+nTjtmuLEUWpOKOqn70Uzg9Q068lt4NUjtJJbRQ6TTJgiIoNx3DqOOc10/g3WDoN8k67vLkAEsfQlT3HuO1esXHh2zk0G60aOCNbaeKSPY43Llsnn1AY5/CqWs+FI9U0WG3bb9stoVVJB0Z1j28+o6muV4eUUnF6o05Sh41eG68NLcQlZElkjKuB95e'
'~$b64_sahne += 'cf8A6q83t5CyxRkZVQdpPUc8iuquJL2z8FJY3mnyqpuiIpiwXkHP3euPvD/9Vcja/wCsQYwQHHX3r0aNqkFKS1MZ6OxFJu+0P0x5q/yqy7DI+lROuJ3wqjMg6/SnvGfvZOPYVvIiJBdMdy4PbpVeTLBd3OBxntTXb5pB0x3p8iZ2H6Vi22aqyITIY1J3EBffgVi6leeZIdm4MON3QitW6uVt8ljkjkLj9a5y/kkYecIx5LHarH2649TXHXTcrdgdmVpUUelVxl5EjXPzHk+g70kzFnDMcHPB9KnjjjV1dZSSTgKVxxjr/wDWqUraiUb6ksdmXDNyEQZpggkKM4Q7FGScdOcVO8zrbSKhGDgn6VsaPp8V/paKeZBnIBwSMn86zk2lzDUTFjRMDrz3'
'~$b64_sahne += 'FbdvpN9bCOby2ZHBaPA++n94Vnvo09tdxRoRI0is5Rf+WYzjkmvoTw34Wt5PA9tp06+Yk0InjZvvRO6A5B7YbOPbrQ4SktBqBxXgLxsdOmh0y+3C1lIC7uDCSeoz/DnrXrXkj+9XD3Pw5mu9Citp1gi1GOcBp4+POQHgjOP7zcH2rqtLvobbTLePUb21S6hCwTb5VGJOgB54JABrXDuUVZ/15F8ousKyadKytsKlG3ccYcHvx2qLRWWdbmZJDKkkisHKqM5RT/CMHGetX7+WOK2lXzYFkMZZQ74yMHn1I4PT0rzHTPH97pi6fYR+TJboiRMX6gA53A/TIPGBgEVs52E1Y9R2e1AQ+lSb1SAzSvGqBd7Pn5QMZzn0x3rOtvEemXN69pHeW7yiURoI'
'~$b64_sahne += '5Q+/Kg7uPujnHPcU+crlL3ltnpS+U3tU+2jFLnHykPlMaBCff8q5T4oXlxYaLayW0ssTtcYzGxBPynjgj/Iryq21G9kkLSXEsg6fM5zj1601Ih6Ox76XgUkNNGCOxcDFc74o8W/2IbeKwht76aUsHXzfuYA646Hnv6V5PHdvcSONvKtgk85qzAdzN0PNaxjqS5aaHrPh7xLb6vpcN1dyWlpcOzKYPOGRhsDrzzWH8SdWgezGjKC0khSYyggqoBPHHevMN0jX4UuwUvjrxWjPMwdvKACknBB61bp21M1VvdEcURtHS5BD+WwYKRgHnpXrvgi+XUNBiVITGlsfIGW3bsAHP6143aajJP5mRnYM4FTW+ozNL5Y8xD3HTFKSuhxdme+7aNtcN8PNRZpr'
'~$b64_sahne += 'uK8vsRxRp5STTYUEk5wCetdXa+IdKvtTl0y2vI5buNd7ImSMYGSG6HGawkmnY3i01cvba8u+Jk0Y13Bz+5tkDcepJ4/OvVdleOfFC6T/AISS6iUMW8qNDxwDt/8Ar1ph5LmfoZ107L1OahuYpLiJFVv3nT2qy20EBSWVVAz68VRsIz9ttzg4VM/oavsyJkE4OP6V0Rk4bGU1z/ENDrt56/SnhcZHeqzRx24xliEG/k81ZgkEpI/2A/5mtoVm3ZmE6VloLjkZ9ak29SKAgcgEZGc04E4f5TkfrWzkluZxi2tAC/MtJj5SR60MZCqlQATweOlJIzrlQVwO5qHViWqciMqewpskZZWAIOeMN0qRYTK2JMYA9aimssy5Vj06VjzaGltRkNqYwQ2zn+7x'
'~$b64_sahne += 'UgTaOBjHvUi5JwSM+gp6Rl3VfVgKr0Aqauim/kQvGuxUTaQcjCirem6hNo99b38Y8xrdt+xiVDcdOO1U9RxLqdwwbcDMwBx1GcVN5RZAgViXYADOSam3uMS+I9sMk0+iee8MjTSW28x2py+5l6IT354rxXVAzanKCLtT5hyLt90oOcfMfXjmvatZeDT/AA9csySvFDb7SkMuyTaABw3Yj19q8UdS17kh8ls/O25j35Pc1x0ne7OuppYrycy3J+XOVXjr+NJENu5iUAA53dqmndSjHzImBc8oMdPX1NNjjDROD5eG4+Y4rWxnco36LqYRUlSMowcycgAdz/WtXR7m3k02dyYxJ9qaON9hYE5+UjjuKr2tskHmSDYwxt6+nWqei2sbWls7bm3szBcn'
'~$b64_sahne += 'CjPQVzV8KqySk7ar8DWlXdK7RBbXJmuNSnYyK8s5OY1O04z659q0bSwudT1SCJRJKEXChwcZGc9V4A7jFUtCt45LWRmPJlJ3c8dBXV+F9HhvtZigNlbXMeDmKa5MasPr685A7kVrKmuRLoiFN8zfVm3pepz6Zbob2+15A1vG4ms9NQxIm3hGJj6DnDZxjk4rlvEuq/2jrEkolnu12qFkuFCsRgcEKoHr/wDXr1+70XRtKspJphdRWsQ+YLczEAZx90N715DqV3bSarcmyA8gyHyvncnHQdTnp60qLbbaHVVlZmVqt00UJXZbSKCicxEEk8+vbipEibZG8MtuCFAKq6jnv1z0PFQ61Cu+KOPcu44yXJ6ADuasPCqA/eJ7/O3+e1NJik1ZkM11cI6j'
'~$b64_sahne += 'z1wSTjYDwOew+lSC+BBzMV7Hcq8c9KBExChnYDnqc4rL1O2ZSGSQsOhB/hrKvVqW5WrJmVOEL3W5cl1y3i+RQm3PJPJrMnuUu3YpOGH91VIqk8DFuhwTio3VIAVyxkDdjwVx/jXJGnFbG7l3Lwt2I6x/9/F/xorM/wCAiiq5WK59P6Id+nhTztZlwfT/ACatqgwYn5xyM9x/iKxbTWLTSYGF07Dc42qoyTxycVpwanZ30Ant7iMjJxk4IPoQelevJe8TBqyLGTH985X+9/j/AI0oiVSSvyk+nT8qFnidQwkTBHqKb5iIcK6MP7u4ZH0/wqbFjixQ/OvH94cj8fSngAjIwQe4oR1YZBB+hoKf3cqfUCkMMUu2kyy8MMj+8o/pTgQehzSANvtSbadR'
'~$b64_sahne += 'SAbtpdtLxS4oGN20uBS4rPl1/TodQOnvcYnUZYbTheM4J9cdqkNC/gUbazb/AMS6Zp1lBeTzMYrgkRbEJLkdeO341NpOr22tWz3NqXMayGPLjBzgf41IXRcCil2is3WfEmmaHEXu7lN/RYUIaRz6Af41U03xppmoK2fMgdY2l2Pj5gBnj39qGF1sbu2jbXFXPxDjeVPsqiNDyUkXLfjzgU648fMzxrBGkWeSGG4n29qdvMn2kTs8UbaoaPrlvq6N5aMjIoLBunPoa0cr6j86lqxomnsc74p+yK1vKZLUXkOWVJAC5Q4zj05xz64q1ca0bOSLzYnlWSONm8vbiImQIxLZwQCR+v0q5qdpZ3EEjTfZ0kKFFmcLlScY5PuBx7Vx2qTNceHrqeSTyp44'
'~$b64_sahne += 'WWNWhdRjcp+YDgbihOfVse9NaiZ2Vrf2t8ZkgmjkeIlXVWyRXhkdzHcSuqRspHcn3r1bwd4Vh0eeedJZCl5GhMbcZViSo+oyR9eleayWccF7dBIggWV1HPQBjxW1C92kc+I2TZAcLkkZxzgUyO5icAhWGenPJqYRAyMCBz79arNayIy+Wcpkjp92uivOad4nNTjF6MwfG0qNDaIpJbc7YJzxivTfDPxLh07RNNs5rCR447eGJXjcZACgMSPzx/nHlHjDKSWqsuHKM5/HGK6q3shDDbFZF/1SyH5uvA+XHbArgqylUblY7YLkSVz2LUvEcKaBcanpzLcmPAAII5PY556V55afEjV4rwXE1wbmIsQYggGF9vXHXt/Sks9egk0WbSvs0paeQysyknBV'
'~$b64_sahne += 'QAMDkc9fYe9ZVjZ209qVuvLjjxvaTBDD0wB15wPTmspJoq/NszotW8Xr4m0G1imhMV4kolfYP3ZGCOD1znsfWuSTbG6yYPBcADvUyNBDGuJWdxgcx47c/r+gqu7byVUSLlWIPYn/ADmt4uUYeZm0nLcQMJwZVTGZFIzVm4kiiXDkAVXLxpbRx4+ZSOhyMetM3pM5MrAgEkIR1x057U3OXJcXJ71itImJJPcZpb2U28G9ULsCAFHcmpLja0spQHaRgZ7053UlME9eeKdm0HUzrfTpJHMkzI7k52Ht/nmsvxJbSPfIoGF8oDkccntXRYLyoCpIDZyo/T9Kp6wRKiyAEMrE9MYyK5ZQai+U0ik9GcZcW5M2xMMF6t709LUkoM4x0Oa2LzRRFBFcCUEH'
'~$b64_sahne += 'k+gqkoG8qW2+9c8J3jc1VnsSz6VJb6W85c4+UN7jPFaWi7lsoChwef5mrGoIsXhmeEy7iDHtDLz1FR6Mp/s6E89/5mujDQd5Rl/WxFZrlTj/AFua5QMc455Ga2rzxBqdzbWEbv8AZzabPIeIEFQoAGefbP41jeanv+Rp4nkkTYXcqOQDWqpaWIcjoE8T3Wn6Fe2QeYz31wJPMdidiAZYrznORjr+FYKz2U1nP9ptHnuZT8sxfHlntkdxULkLEN+8qOcKec0yARyN84lHsTzVxoX1uS52LKefe2sKyzb0hBREJJEa56D8e1afh/S9PbUbRL+/W0V4XmMrKrLGwOVGCD1xyPeqZS2jRjt3/L8qj72aij0i+e7tYDBIJrxQ1urnb5gJxnnt8p6+lJ0U'
'~$b64_sahne += 'uoJnoPiX4jHSntrDS2tbtWhTzbqI4CNnBCjGOg7jjNc7Hb6Ho2pajqtlfPdGynhNslvOoMgbG9iSpyASB0Fc3NaywuYXGJBkZ3Z6HHWoxaSYL5cru2/KecgZ6daPZIpyPULX4pQ3V9BAbFYIpMbpHlzt5OQcDjjH49jWff8AxG1a/igudLsntihbcMecjg8YbgdDyMV57PbyykBpHP8Avc1saLrGoabbxQwXksMcUwlARtvzHr29ql0bIam3oaOsapr2saZC2soGhR5ESUxhNzYG4YHoCOfeubmlaSTdkFc4AUAexrUuZLzU1uFZ7uaNGLLFuL4LcnnryayoNyuI3iYKAR846Hn/APVVeyViXJkBhgEpSWcxKFyccnP51vQXlhNDChuUBVVDFmCb'
'~$b64_sahne += 'sVRaCNFQGG3bcdvKZI4PvU0KRlcukYzz0HpVxutmJ2tqh+sXVtcxo0Ma71kz8shbIx6Z45osNQ1CO3MMF5a28TtueOUj73r901nKjb5EKssbn5tvBI9M1qWViJbdJHGmyMw63Eqhhj2yMf1pNTv7z0C8XqtCtPfyecFEcTlSQWSNQPrwOR9a0At1JCJJZ9KlIB+UOhccdgQD0qMaRM1xEVk00KnCg3MewjkkMCf88VPPaCziwYNHHABa3kRmH5MaUU76g9DOuI0eQkgggBfu5H1rZ8OeJNK8J37TtZTT3EtrtDo/CMSTgj04Xp9ayGkV5GA8zAPXt+FU7mEyXICbD5hwDnrx05xVVFoTF2O+f4r3UmPIsrdR3yHbP6iuU1jV/wC1759VuYFWWbBK'
'~$b64_sahne += 'L93gbR/Q1RCyRJ97iQZYdR/9amtnZ8seW7cY5qUmtYaDlK+jLKXpkDhIScccYqB3GN5KDP8ACRk9KlmG6IKOFbqARuz/AIU42hMZjxCx253eaMEdcZ9aac+olYpySGWN3RQoGAS2OfYetT2OBE7sd+FAyBzjNV1UowPlnevQ+h9qSFHeXYyqqjg7Sc/jUrmUrsbtYuQ3cMsm1Acj9aSS4VjIiKzEDB4IqDyWjkDRAjHvUohUI7AgsO397/OP1raVSUo2IUUndCJLnbvAAjGev+c1DM6XalwuDn7vcjr17VYhjCvsdt2VBwQe9KyIm9EMZznoOfzrLlbWpdwsPnOcenXrioLkeXL5kmcdiPX2/rV21wF5Kjj6dqrXcaO6s+SoOCE4PT6Gm4XihJ6i'
'~$b64_sahne += 'W8dxMyrFLbKGUMqs2Ovb61qR6FrEEZvZY7b7PAQ0hEg6A4x9axw2yRWjWRRHwoB6j1Jx1ro08WG40waXNYrHHJt3zByScHPTHXIrVOVrIGo28zDdHnfzEjQbyW59T2qhdrKz7VPyoM/L0z3rQWFmYyGQ8dOepyev5UhZjOIyDvL5JHf8azje25NtSpLavHbZG4uTyc+tTaZFM0rbw7EEjPWtKW3t7eLdNcSSE/wKQf8AP1ok1QR24Wzha3j5BYHc2R+Va8uoubsVh4evtRnWLfaQyOCAkr+WST04PHNaKfD2+jZTdXDRqMZeELKAPpuB/Ss1ZMwO7b+nJI5ao7eVWY/6OGAGPm4zk1LiVc2dU8OWWnaJe3aaxbTtHDJIECgM3B4xuzn8KhsPDEce'
'~$b64_sahne += 'hWlwdWsgy2nmMhbkEqTjrWFq2xdGuV2DfxGCerEkd6m1Ax29i6bSAkBAweOmOam+tkMseDNHF/oq3I1C1tiZnBWQ/NgY/nWrpOiXula9a3i/ZdTjik3ssMiFhg8EBiAD0x1rmdAaJdMhVy5cs3Tocn1rWYQrIrTbxFu+Yx/eAzyQDwTTUboG7M9N+I+rxw+FJfK3M8zoo2Njac555zjj3968esIybpGOcAZb9ea1TcSCLypJJCkjDcrckgNx1zimRQwRzFod+xVJw/Xr7VCp8isNz5pXZnak6zajbjOAuDwMnrn+lWWBkwFGADklu9V2ZW1UPg4QdPw/+vVx2z8wOBj0qoJcyuTUfuuxXmLKxwAxxwBWbJaz3M4MjYTHYcA+g/xrTYPvZwRke1Mu'
'~$b64_sahne += 'GeC3eTAZVXJ4rLFxbV72RnSdjBuoTkqshUA8njP6Vl3EQVjtOR9c0XNxPcyMzSNgnoDjA9KiRGUEZOK5YxaWp0N3EwP8mipPLWiqug0PZJwJ0GFJdTuLdz61c0h7izvkmjEpCDcUHyh+Oh7YrUF3Ao+Wyt14I4BpDdxMMGzgI9DnFehcySLsPia4PySacXkAyQhI/TFSHX5CcnSJCfU//qqnHqjROZI4IlcgKWGc49KlOvXXoPzNPmXYq77kEeoTLOJGs5HwThHyf6U9vERMnNrCjJkEYfOaeuuXK87VJ9xVCUxzXEk7xZaQ7mAYgZqudMnVbF/+2Lx8MICB1BWOT/HmoLnW9QhZJC8kak4P7oj+dTx65cxIqKiBVAAHPSoL/UH1KERToCoO4YyO'
'~$b64_sahne += 'aOddgfqP/t29f7lzMcc4WBaH1m9dcGS/HuqKP6VFaXX2Ji8Ma7iu0lsnin3eoT3YUM8keP8AnkxXP1o512C77ijV7sEEnUSPTNVIdWkjMpm+3yEHKjzmXA9DzRmX/n6vP+/x/wAKha0RyWaS5JPcyf8A1qOaItSO88QXLOTC1xDGeMLK52++Sa5yT7QkjSPlmzlmzyT6mumNhEwIMlzg9f3nX9KiOjWzcbrnpj7/AP8AWqHyhdnOXa3F1BCGzhCdozwCfaopDcwpHt3+WcHAYgbvX611B0dSAq3NwoHIyFP8xTP7CXGPtc+M5/1af4UnygcrdQ3F2VAiKy7jn/aJqCKW8QCHZuz8u012R0UsQWvbkkdPkTj9KRPD8SSeYtxcB+u7Ymf5e9TZbBoc'
'~$b64_sahne += 'W8Nwm6VVOAMtj+H6+1PMV1Ekb5Odp4Ixgf1rrrnSLS2haS4vZo4z8rFkTBz68VE0Oltw+sE4BXkJ09OlFkMzLK8SCJVuWmcntE20D65FWnvBJH+5tmQ/3nuGP6YovbW2uQi22uwYUEETqp/LAqo2iXO75dX0459TzVqVlYaRC7XUpKB9xB4BkAz+ZqvczXEhKMuSvDHcWJ/EH3qw+kzqGjbVrIc8jDf/ABNRvpstnjdeRTJINx8knjHA/nStcd7EsczxxbgbyZhtQhZfu9cYGe36VCWjVRIIpU38/PyR/nr+NSCRY2w9vIqAffZDj6VB9qC7s5x/Dtjq78pHKpDWlhUklipPsaRJ4yQqtk7sj3qSW8X7ONpPm8ZG3FLZ3ZyPNjYnOQcfpxVuTZCg'
'~$b64_sahne += 'kcV4zYy6rCh6CPP1yxrrzsieIgqoWPb09sVyfjWdJ/EKqIinlxqpGc5yxb+uPwrvZdRiF0kv2eQp5YUhk78/n1rkjLVnS0rIjsZraFpGZ41wcdeoP86jmukYz7QNjLsQ+3JH8x+VXrS30+7TLYjbavR9p4HJwaz0tvPfZAyufQkDpVpolprqZxxk85pJFKkHBBIznH61fmglt5EEkbKW4APeo34YjByBzgVpoSU0HAyO9NZfnFaSRPIQscMjsRwAhzTJdsbhWUhgSCp6imIoSKSOeT71G0OCOp5rR8yPuwH+9xSh4gRiRM/UUuULlDYcYzgelNkgWaJo3BKtwav5TcORyx/lT9yf3hRyjuZI09ZbIQTMWAYHzCOfyrGOmSJrscMTZDsWBABwOhyO'
'~$b64_sahne += '4Hcelda7xYKknp2FZk8ap4g08gHcVdRtH1wAK5cTh+de7vaxtRq8r97Yg8Uw/ZdMmUYAJjXA9c9vypmhp/xKrc+oJ/U1N4zaQ6SySKVZZk4x04PWrHhjDaLACpJAOPlJ7mlh1NWVTew63LrybD0Qs33SwHUAZ4q7CI8+Wp3Ejk4ojj2SeYscqnuAhGf0q1YaO8kkrYEQBwd30Bxj8aupHW9zFXMqQOkvlgqfTHp2qU+dt2FVDAYzx0zmt5dLtF+ZiZe2QQAPyrIn2vO52YUngKcAVcKl9AasUy7L0yCDxxU9uWuZ4hLcOihSBITnZ7c9qR4xgDB/PNMKlenHtVgOneaKXaJ1mwcFhzn/AOtTPOcjO0Bi5zjjjAqaCyaVd7NjPanPZBBnJP0pXQWK'
'~$b64_sahne += 'xklBUgEHvyTmn3B3zbVOEzwRUsuny4LRSg9wCKqSx3cX31AHrRe4WL1pIY4H/wBJaN2JHDEEVU27Ru3yMWJGW55z/k1WV5nbaiBj6Ch3njOHj2n0NAFlWkYr5j5ADYz64OKkjvGQbfIz75qgJ5WHEYJ+tNNzJ/zz/WgDXsnjRpnkdc4woJqIxRSBXNyVIAyAeOlZgunyR5Zz9aPtEmMCJs1Tk2JRsa0ghKgLMoyeuelECRRSBmug49DWUZZgBugkAIyOOtNN0f8AnnJ+VTcdjp472yTDSJbyYBGCxGfris6TXLFsgaS3AYIxlfIPY4x+lY5u/wDYfH0p4klcfJBOw9RETSY0bcd+l3bxyNFbW7ICoEa7SwHdgT1pkjGVdqvuOQcA9s9axHufLO14'
'~$b64_sahne += '5Fb0ZCDTReRgctz9KdxWOhaT5gN4/OnNIhk+Zsr04Nc39sjz979KPtcZ/jWnzBY6z+zref8AeLKxDAYwwqrNamzaV9wZCOG4yT71zv2uL++tC3MZydyVKuU7WN22uT5m4kMB2JwKszXnyOAqD5T3rmTcxkffT86UTof4k/Oi4rHQx3ezaCyfdHBpZbiNlyGjHsGz2rnDMuR8y/nSiZT0K/nT5hWOgS5RTkmOXA+6TjP41DLdBnBUeXznarbgPp6/jWL5gz2/OgSDPGPzpcwWNXc/8UrKSehOMU8FoiymUAjOcnvWO8hJyckn1NG7Hb9afMNI3rWRpAzM6EDAGcDmnB57eeIwyqGOQVVsgj3zXPl/am7h6GjmDlOolsWtWDS3KeY2SyKwOOe/apH1'
'~$b64_sahne += 'RIoWghSNAxG49SRj1x9a5Pco9fypfPZUKq7hCclcnBp85PIdBDOz3JBZQhXO0dBRPMyXAUMoTbz6n6VzwcDrmjevrQ56WDkNDVJDPbQw79/mXMa+5A5NSa7cOtjcqpGwqV4xzWSWHrUN0Q0DjcelLm0HynReHwBo9tu2qSCe3qatxSh87iCfr0rkoHCQxjd0FSeaAcFhk9s01PQTidaWXbwyj06U2EBQcuGJ7k1zUMM87bYYZ5WxnCIzHH4CpTp1/wD8+N7/AN+H/wAKHNNWBQaNe2topLuWQNuLZ+Vf8+1PN5bQM0RskkwfvNI4J/AHFZVvo+rXBc29hfOUHzbYmG0e/FSp4c11j8ulX7Z9Iiaz54p7lOLZfF/aD/mHR/8Af2T/AOKqK9uba6tZ'
'~$b64_sahne += 'IFs1hLjG8O7FfcAtgn61VfQNZR9jaZfKxGcGJs1dsvCOsXluZUg2EOUKSnYw6c8/WiVSNtWJU30Rzd1pWn2peaSaaOM8IiqGP6nmsia4dgfKj2qBgtjluep9K9Bn+H987IZZ4MLk7TuwT69O1QP4CkBeR57Ug4LAlse3asJSh0aNOSXY88y/95qK9BPhuRCVC2GBx/rP/rUVz+1fZfeg5X2PRfKpRCPWk8zjvR5nHevVOK7HeWKPLFN3j/JpN49f1pWHdknlqe5o8tfembxR5lFhaknlrR5S+hqIv70hkoDUnEa+lL5a+lV/N+tHnHtQFmWfLX0o2L6VW85vWl81vWgOVlgIuelLtHpVbzW9TSGZ/U/nQHKx9wbtZV+zwW8kZHJeQqQfyPFVzcao'
'~$b64_sahne += 'oB/s2A/NjC3GTj16VL5z/wB6jzm/v0FJMhk1HUIAxfSJHVRnMcinP07moh4iAG6TTb1BjP8AqzzVsTH+/S+ef75pB8jOv9Wh1GwlthbXaecuN3kltpz6D6VUvr5L25kZEaFxH5eGhcvtVgwOMYHI/Kt3zj/eP50vnn++350FJpbI4tGWXAWWERpwW6Dglh27EmkSFJIZG+1We6PAVAw3MM/pwSa7QSqAV7HqMdfrTHS3kj8p4Imj/ulBijmY7nGS2k5uZIobm2aME7XMygMO341Xaxu84Lwt/uzp/jXbPY2MoAeztyBz/qwKebW0P/Lpb/8Afpf8KOZhzHFjRtXdCyW0sq9MxuHH6Gk/svWYvmFleL7hT/Su6iVIIxHEiRovRVGAKf5hHOf1ouLm'
'~$b64_sahne += 'Z569tqR+/b3hI/vRsf6VFm7gbOyZGHfYR/SvSPtDev60huHPf9aLj5jwjW5WufEh83cSGjQ7uCcAV1wvJFORJjB45rB8QT/afiRcOva8jU5HcbQf5V7LJsZjmGI8nqorKD1ZrN6I87bUp3Uo0gKnkjApv2p+mVx616AbS0PWytjn/pkv+FR/2dp+c/2fbZ/65iteYzucA1xuOW2ntTvtz7AgZAo6DAr0EWlmo4srUf8AbJaVYbdfu2luPpEv+FHMFzg7TVns5vM2W9xgEbJ13L9cZHNMk1Wd33CQJjIAXgAHrivQwyKMeUgH+4KY0ds/3rWFvrGv+FK4Js4JdZuQBmRHI6eYA2Pzp0et3KTCXdF1zjYMflXdfZ7I/wDLlb/9+l/wppsbButhbH/t'
'~$b64_sahne += 'kKV12HzM40eJL1c7Rbgks24R8gt1xzQPE2qgcXX/AI4v+Fde2m6Y3XTbY/8AbMUg0rS/+gZa/wDfAo93sPnkcg3iTVG63I9fuL/hWVq+sXMuu6Rcv5ZkgdlGe/fmvRP7K0r/AKBlr/3xXJ+NLezt9Z8OeTaxRKbk79i4yMp1qZKNtEOMncwPGWpzXWjSq8SqstxHIxXPJAIrU8CXmpJoVvFawxmEM/zyA4zuOa0PinHBH4UPkwpGRdRfd9PmqX4YtC/hKDcisyzSg57c5qHbm2LUvduW5YNVuH8w3RQcfJGuF/WqktrqG1lae6KnuAK6wPCOAgp2+IjG0UcrFzo4mO0aJl8r7Qu0EBVHHPXPHNTNaHbn7AM+pZv8a64rB124+hxTDHbN1B/76osx'
'~$b64_sahne += 'cyOGuLaSNSdu2q8UW4hfXvXeS2FjMjIyEhhg/Mc1QHhrT1bcks6+24H+lXF2JujCChSAD7U5lGea3T4esj1mn/Mf4U7/AIR6y/56z/8AfQ/wpFcyOfjGVxnpxTLoBYHORwD1710f/CO2ePlmnH4g/wBKR/DNpKhR55yp6jC/4Uw5jjdHXNxISP4eM/WrerKos2zgnIwfTmtr/hFEtJw9n8424JmlwfyCmob7wve3iqokt4sHJ+cnP4bRTbu7gnpYxfD6KVmkZRwQMn0qvYQxTXxjlA8shgOfyrbi8Oy6ZuWadpVkHSBXOPXOFNU5dGaENLarMXXlFMMuT7Z2gU7gYtlCk1/FG+djNg47ip7eOOTVUQL+6MpG32zSwaTqSTowsbtAD97ym4Hft6Vp'
'~$b64_sahne += 'voRhmjkhF3LtbJH2d+f0FO4jQxC4CTJvUdumPpiqviLSraDS472CJVDSCMMrcdCcEfhVpI5ncZ0+4XceSYpMD9aZr2n3E9tFBYW1w0f35VZHG5xwMAj3PfvWVtU7ltlbwVpaXpuZ2g84xFVGVyFzk5+vFdfBpkvnSusbkyEZB6DAxxXOeEW1HQnuBNZ3axSgHakW4lh39uP511EWuSzyKn2a/TJxueLao+pzUThJyumOMkkJJpdyP+WTfpXPaj4Lt765eeSO5jdzlth4J9eRXWi9lUYEjCj7bL/z0apUJLVMTnFnmeteCrjS7Z7yPdLbx8vuXDIPX3FczsXcvFeueK7+YeHNQxKwzFtP0JAP6V5Tb4a8hyMjzFGPxFbwvbUltdDqdL+HdzdwLPcl'
'~$b64_sahne += 'YdwBWP8Aix756fSt3Sfh9pkDsb2yNwT08yQFR+AxXSNOxJBY4zSee+MBjj61m+Z9SlKKOS1z4Y28xEmkOkBOd0UrEr16g84+lclrvg+98PCJrzyWSXIVonyMjqDwK9ZMzn+NvzrjviLMPs1hGWYsZHbB9MAVUOa9mDcXsefNbKMUkVsHOOfbFTN3P1rovh7bxTa27yIGMMRdM9myBn9TWjJIbH4c61fwCYQpboRkefIEY/8AAetNXwFqETMk9peFgeDEAR+fevUQ/tS7x/dqL9xNnkl54M1i1iMv2S6ZV64XJHvgVkTWNzbuVlSaMg4+dSOfxr3GS4hgjaWVljRRlmZsACuB8XeJ7fWUW0tocwxPvEz/AHienyjsPr1pp3C7OKCTIR+8arC7yMlq'
'~$b64_sahne += 'cELMWP4U4iqsO5CzsOnWnqWI+Yml2AnpSkdhRYdxjOw4UHPvSGRhyxqXaAKu6V4futaZnXENoh+edxx9FH8R9qmTUVdjWuiMy3F1e3SW9tC00shwqL1Nb+v+FH0LQVvLy7BupHVBbouQM8nnvjFdDp9va6LE0WmRbWYYe4k+/J/9b2FYfjad5NPTzJSxaYdep4Ncf1pSmoxL5LK7J9C0zS30izuJLNppnj3P5rkrnJ6KMcfWtu2uXtECWkcFsAQR5USgg+ucZz71jaMpXRbM+aQPL7VcCscncxWuGtUm5O7NI2SNH+0r8ncb64B9RIwpjXl1ni7uD6/vW/xqoGG0E5GOuecVMsJI4cnPf1rnsXcVmmf70rMM87mNII2Y9akji+UncBjtn+lSJGQu'
'~$b64_sahne += '5W6jPSn7MCpJFMowpJyPWq5F3n/lpz3xVqe+ET8AE1D/AGvORgDGD2q40fIlsg/0gHnfTDI7HaXzz0rRh1Ev8r8+5qG62MSQEAPtVKlqI5C58VPFcSxgZCuVHPofpRXRFIScmOLJ9UFFdSVP+Uk7Ln+9SZPqaTb/ALJpeP7p/OvZPM5kLn60ufem5H900mP+mZNFg50P3UmR6im7Cf8AlkaTy2/55UWDmQ/eB/GKTf8A7YpNrf3EH40mxz08v8xRYfOh2/8A26Nw/v03y3P938qTyW/vAfhRYOdDt4/vmjcp7k/jSfZyf4/0FKLVj/GaLD9ogLDtj86Tcf8AZ/OlNsR1dqTyMH75osHtEBJPdfzo+Y96Xyhj77UeWvqxpWD2iD5vejL+9Hlr/tfn'
'~$b64_sahne += 'RhP7h/OiwvaIC0n+1SZk9Gp3yf3T+dL8no1Fg9ohu5/7ppQzf3T+dKW9AfxpCZO2PyosL2iF3H+6fzpcn3/Ooz5vr+lH77/IosHtEP8AxNL+dVriUWsLz3EiRRIMs7nAArn5viDosTFYnlusY5jj+U/QnFRKUY/Ey4KU/hVzqaXBbgVg2HjDSL51jEvku3QTLtGfTPStxUBIOBg4PWiMlLZhJOGklY8dlK3vxAkCHCyajjJHT5/T8K9kLDJO4/lXi2kET+N45IzlHvyw7ZG817OIgeiiop63Na7tYXd7/pSbvel8r2FHk/7QH4VrYw50AY/3h+dLk/X/AIFUNwYLSIyz3KxqPUDn6DvToIo7mJZYrnejDIIqW1exV3a/Qkw3of8AvqjD/wCWpfsT'
'~$b64_sahne += 'DpO1J9kcf8tHNOwucTB7kfnRj/aH50fZ2/vPSeSfV6OUPai7Qf4h+dBA9qBER/fo2n0b8aOUPaoQx57fpXE/ERdl5oZPA89v5pXb/MOw/OuM+JgC2mnTn7yTMo54xtB/pUyjoXTq3kkTfE9HXwwxPT7TH/7NSfDBHfw0dhwBcOP0FHxJk87wfG4+680LD6EGj4VMy+GpAAD/AKU/8lqLe+Xz/u7nXeVNnqKPKl/2ak3ufQfjTcMepH51pYx9qJ5UndRQIm7rTgP9o/nSjj+I/nRyi9qN27e1Jj2qXOP+Wg/E0oYd3U/jRYPakODS/nUu5e20/lShx/dH6UWD2pFtJ7H86dsbsG/OpNxx0H5imnd6GlYftRhR/wC63503Y3o9PJb0P5UmT3QmjlD2'
'~$b64_sahne += 'ogU/7Y/Clwf7z/8AfNOEgXqjfnSeandZB+NHKHtRuGH8Tf8AfNL8397/AMdp4kjP8T0o8o/xH9aVh+1Iskdx/wB8mlyfX9DUuU/vn8zSFk/vn86LB7UjHPf9KfsNHyH/AJafrS7V/v8A60coe1IbmVLWF5pPM2IMnYpY/kOTVD/hJNNHHmzfjC/+Fauwdm/WsvVree1ie5TV7i3ZnUIj7GjBJAxgjOOfWhoqNRPRmF4s1M6laRQadNKUJbzkMbjeOMD7vPNcrBZX6HzooZIpIzuUmNg2RyCOK0L7xzrVpe3dvBqEVxFA5VJhAoEgyBkc/WrFr481IiN5NQhbJ5jMKoW9vUVnUrKmveNoq+x0qeKIEtEJttQmnVF3KLdhubAzyRj1pP8AhL4u2laq'
'~$b64_sahne += 'f+2FY0nxGvIzgWtqT7s3+NV0+ImoNISy28a4yFZcgf1rF4umNU5PodND4njkbD6bqkQx9425P8q5fxS19qV7JdRwXRtUQBVeFhsAHJ5GBn29KhuPiBrM7NHEYogP4kjGT785xVc6nq98MT30xQgqRuJyD2x0rKpmFOnqxqmzFcZGcg57A10ngTUYNOvbkSiV3mjVY0iQuzEHJ4HtUdp4eN+jiGAFUAZ33Bdo9cmqtpI3h6+FxFJHLPHuVeMrzxkVcMdCcOZpr9R8j2R6ZZ34vFdhb3MAU4Hnx7N3uKr6vrlpo0W64fdIwykSH5m/wHvXE/8ACW6s0rM16SSo/wBWSAn/AAHpmqEyT3UjTPI00jnJZjkmhY2hezlb1J9nIn1jXrzWX/fttiU5SFfu'
'~$b64_sahne += 'r/ifessgt9BUjo23hTSbdoA5/GuuM4v4WFhp4FIafikKk1QDMUBe3etOx0O4u8M2II843OOT9B3rcttOtNJwwBeTH32XJz/SsKmIhDTdlKDZlaX4cknZZb0NHEOfL/if/AV0IuAkccUUWIk+RVXgKB6VVbUrhuAAMZ5qoWlJZjI2T1wa4Kkp1H7xsklsaLsGAQkHPVmXP6VznjJibW3G9W/eE8fStlLxAqho3Zx1Jbg++KwPFs0UkNoqA5BcsRwCeO1KhBqogk9DW0ppv7ItFUg4iBwF6D3q0y3CAEJtwclic9aj0lS+k2CqFKbBlQMlvatLyBtMXl7AevUZ/H+lZzj7z9RrYiTzS21Rgkc5cYqbyP4Q29gB8pPH/wCr3pLWCGJ8MqucYB3ZyamY'
'~$b64_sahne += 'STARxxuqlsbguF/L0oURkZIilPzsMLwDng/WknuVjiYhWDkY+7gYqcoqRK8iOeSqqFyB/k1SvWSV9iiNeM89sDk1pGF2JszJJC7HjGTkU0sQenSnMojbaCrAdRmoC/JGM1vymdybzSAMcUpmLDlvzquz4HPSk3qeACaLAWxnHVaKqFWz9yilYZ3xuT2jX8qPtL/3VH4Uu4eg/KlDD0X9K9o8HmY3zZG7n8KTc56lvzqUMM9qd5yD+7SC5DtY/wAJP41zHiHxDqvh2BLi7060eGSQorRzMSD1GQR6V1ouFyBniuB8fanJqWjrE628flyF/LEhaRSG28jGBxzUvVpG1HVla2+Js08yxJpcJZjgbpDj+VdRp+q6jfRxs1tZw+ZN5PyuXCnGR6eleV6T'
'~$b64_sahne += 'ZSNKlyCuyN/mXueO1dpb3M0Wo2q+ZJBCQJcRBZFZsHaT6YGeKyqxUXuztSutEvuO4itbgZMs6vnoFTaBUn2b1YVgxape6gsckf2lQHaJkRQpyOhbI4Y4zgdq1rO58yNtytuR2Q78Egj1xxTp1FLRJnFUi1qycwAfx0gi/wBs0v2gD+BKPtRHYD6CtjHmF8lv7xpfs8nqab9sYd/5U03r+1Fg5kS+S394fnR5R/56KPxqD7Y5/u/lR9rb0FFg5yYxc/60H8aTyf8AbqE3TmgXLep/OiwuYm8oY+/SeWB3NRiV26Z/76NKNx7D8zSsPmJAg7ZpcEf3v++absb+7+RpNq99350w5iQcdc/981S1vWLXQ9LuNRu2IhgXcQFGWPZR7k4FWCq/7VeefGWY'
'~$b64_sahne += 'f2JaWqlwJJHkPPB2rwCPxqKkuWLZrRjzzUTgde8aX/iW+868fbCp/dwIcJGPp3PuajW4LlRHINuMmuZBOetXIZinOcmvLmm9We/BqKskdXDIwUZfjvzXVeFPFz6RPHb3khewZgrZ5MP+0Pb1FefW1+FVct79K0dNnS8ulSVsRqpdsdSAOgrNSdN8yLlTjVXJLqaPhZPP8V2ZTJ/0ndkem7Ofyr2vKE8SN+VeQeEYFXxfb7AVRZNwVuoBHT8M16pdXiWcPmSA8naAD1PpXpYdrlcjx8amqigty3lf75rI1TXYLMGO3bzpv/HV+vr9KyNR12a8GyLdDF3APzN9T/SsskAZJAA9e1YVsX0gbYfA/aq/cS3l3PeSeZNIWYdPQfSrmk6olsVhmlWPcf3Z'
'~$b64_sahne += 'Y45PaudutVBPlWYErn+P+EfSqjWvn5kuHZ5D0IP3awjQnPVnbKrGPupHqUVyvIl+QjvVkAEZDDFeY6fr+o6OAkhN1bDsx5X6en8q7DSPEVvqEX+hzDIxmJ/vD8P6ito150tKquu5x1cJGp71LR9joAGHRj+dBz3JNNRzJEJVZWB4Pqp9DSeYf736V2wnGa5o7HmVIyg+WWjH8+p/Olwfc1GZm9j+FJ5rGrsRzEoVvUiuO+KMLnRrSTd8q3GD+KnH8q6wysPX865b4jMW0CPPIFyh5Ps1TNaGtGX7xFfxs5m+HljMcHebc8f7pqb4TuW0C5Qjhbkkcc8qP8KyvEExl+G9iSwbDxLwcjgsKt/DBtuiXbF9qifJOcAfLWP20dcnajL1/U9AyB6/lSce'
'~$b64_sahne += '9Z63YLQKshJncRx8/eJ7/StG4sb20DNLE4VTgtg4B96vng3ZPU53SqKPM4uw0gehpuB6GovMJ7tmjc395q0sY8xL+7HXdS/ufRhUPmNj77fjSiXPUk/gKLC5yU+SOgz9aT5D0AH40wup/hP5UmY+6iiwcxIAvqv50uB7fgaiAQnhaURMxwqOSewBzQF2S/8AAh+dG7H8X5GhLK5kJCW0r7euFPFPTTbyRSy2zlRUuUV1NFGb2TGbwOuTSEp6NVtNDvWVW8oDPGC/I+oq1B4blJzK4AzghQTx69qzlWgupoqFV7RZklk96FCscKWJPYAmuog0a2hP/Ht52OnmcD8h/jU5s52UKGEaDokY2qPwFYPFx6I6qeBm/i0OSCZ6Fv8Avk04Qt/t/lXVDTXx'
'~$b64_sahne += '96nLYHHBB7VP1ryNvqH945PySezf980G3ZPvKV/3lxXXrZMvcU/7GZPvfOfc5oWL8hPL/wC9+BxE4SKJnYbhj7qjJb2A7k1zuoaNca7YXMOl6dJPqTqoSIfL5QyPlwTjJxz0zXS/E3y7OwsYlvYrO4eckBlJDJtO4sADhRx256CvJtJ1jXdM3y2Us68GXMfBAH8X4evarU3UV0iVQjTdm7la5j1LSpnsr+za0uhj5Gjw3uTVG4mgtnCS7pJH+8w4UVLfa7czyTXl3PLcX9wxMs0jklh6ZPNYks7TyZULHkbcJ6fj/OuCpT5pN2S9P8zVNLY0Ip7eQlRKwYcfMcD60sZjkB8y5QjfjaD1rOBwpAJG7g1FPGeMkkAVPs7vRlcxduNSZWaK3AVRxkda'
'~$b64_sahne += 'rQ3MxJJd3jz82Cc9frVUE4xvznoBUtqzLKuxu/pWippLQm52ena7eRWscTXjGOMERg/LsX09/wAap3E7PubBz1O84/En0rHlaROq7VPylU4DfhVe6nml+SSViq/w54Fc3sOZ3ZXNY3hKkchi8wF8Z2g9KaNVSGbyGmKMgHzE4Ga5xN8TeajMrf3geafy7FnYknnmr+rxFznVQalBKxVJVduueuavadY3ms3Bt7CB7iUKXKJ/Cvqc9qwNLkjaERrtV/TIya1Lee40y8DxvJBPEwIZSQyminUVKWiKtfc7C2+HGoBQ99PFBnnZH87fn0H61et/C0NiSYoXdx/G/J/+tWh4Y8dwaiEttXxHOflW4XhHPow/hPv0PtXSTXNqJBEkseSM43A8etaPEe06'
'~$b64_sahne += 'mihHocidOumY7I1jz1PU1G+klMs+ST61088qrnBHtgism6lZs9anRbFNGFNbqh6YxVKC7iic+daJcLu6GRkOPTIrVnhZ8sxAAGeawa6sNGM73MajatY6C11XwuwH2zQdQzjnyL/gn6Mv9avtZ/C7V9i3kWuWpXgbpTgZ9SoNchRmun2MVsRzs9U0vR/hu9vFbWuqZSNcKs12VYAd/mA5rZbwB4dvosW0s5X1juRIMY6dDivETg9efrTo5DEwaJ2jIOcoxXn8KzeGiylV8j2gfC7Rk8vM198nTcyn/wBlp6fDXSUOReaiDjb/AKxQAP8AvmvKLTxXr9jgW+s3yAdAZSw/I5rYtvin4ntyN9xbXI44lgH8xipeGKVWPY9EHw+0pYvLW4vBxjO5c/8A'
'~$b64_sahne += 'oNU5vhVokwAN1qI9cOnzfX5a5+1+Mt2uBeaPBJ6mGYr+hBrZtfjBokuBc2d/bHjJCrIP0NZrDuOqRXNBin4P6CxP+lalj0Dpgf8AjtQTfBnRWjxDqOpRPn7zbGGPpgfzretPiH4Xu8BdXiiJ7Tq0f8xWza6nY3wBtb60nB5/dzKf60NNblJRexwP/ClbAf8AMavf+/Kf40f8KUsP+g3eAf8AXBP8a9J8t/7hpCpHVT+VIfIjzj/hS1h/0HL7/vyn+NFejYPoaKQciPJrSwS/j32d5BOMZ+Un9eKsf8I/cnq6/ga2PBItZtHBRgz+YxcbNpGegPr9fw7V0PkR/wB0VUMdVauzmjl9Fq5wv/CPz+uf+Bf/AFqcNBnA+6D/AMC/+tXdCCP+6tO8hAM4'
'~$b64_sahne += 'UCn9dmP+zaPmcD/Yl2OkAP8AwKuH8eeG9SstMR7qeP7HJclUXaAUL5PLd+49q9wlvNPth++uraPH96RR/WvGvjdHZ6ne2mo2GvWL+VCITZJIxkkPmE7gAMEAHnPPFa0q8qklGWi+ZEsHTprmjucBZxrZs1rHKjl32/f3DPTggYNXor5vt0f2kxkwAIMkhl28g7QM1lHQr/ev2eV7gYyXCvGo+hfGfqKtro93ZGFLi4jdnY/Ikm5hkY5HX8s11ShFrczTZ0+mTLqGv2mnxXJuWuJThYxgFjz94nk9ckV2em+HtSks4XS1YiRdxYsPmPr19q5bw/4K1nTtasNU0S1utUFtIJfMe2a1jGB2aQjdn2A+tey+HLa/h0qOPU7a2trkPITHbvvQKWJHP49K'
'~$b64_sahne += '5qleNJ/u9fzNFhPbfxLo48eGNUP/ACwX8XFH/CLap/zwT/v4K9C2D1ppQe1ZfXqnkP8Asuj3f9fI8+PhfVO8C/8AfwUf8IxqQ6wr/wB9iu/IFNIHpR9eqeQ/7Lo93/XyOB/4RrUR/wAsB/32Ky9fz4YtEu9RjZIpH8tSvzZbaTg46dK9PZR6Yrw/4veenilt93NcR+UpjhI/dwjHK4Hfv9COaaxtR9jKrl9KEbq5twajZzwPPHcRssa7m2sCQNoP584+oIpNP1qw1Bysd1tVcEs52jBGeprgb+3LQ2sdkxS1VA0p6ZbJzgev+NRXHhy8S2Z4bnzHEv8AqThcoR1BzjPbGO1Yyx1SStzJX8jBYWCd7HpK3CMVxIp3narB+Cee/wCFXIdOvLhWeGFp'
'~$b64_sahne += 'FU4LIQQP1rkra+MdvaWl3EqGCLfKSwCQr2z6tgA8dea6v4beKYdZlvbVItkKyL5ClQCAQc5+uKinmNVfGk13Kjgqcna7Qv8AZ12Sf3E5x1wh4pv2eYHBjmz6YNeg+RQsGDkEj6GutY99YmryldJHnhUA4bIPoc5rzj4p3mm6nYWottQgmeGaSKRY3DFMqM5H4Yr6EvI4khffcJbM6siyswXaxBAIJ796+Nrm0ktdQuLWYYljdo2B/vA//WpTxfPG1i6OX+ymp817EX2G1ddigggbg+fvCmLYwrNISZBEgzz6+lWIUKHaRle3tTpAoXaZGb6nNc/MdziipbxtdOQqrDGvU46VsWFnHBOkq3KsOQVbgms0EthAu2Mc7fU+9WLSAtLubr1LHoKmeqNK'
'~$b64_sahne += 'ejOz8BxSjxNHM+4kBiWPI5U13XiZ82ltl84uV6fQ1xvwcS51r4gWhD/u7e3k3qehjA+7j3JFe1+OfDGoa9pNtZ6YsMc63SSeYwVVjUBsk8ZPXoAa3pYlKHI0ceIwblVVWL2/zPILu5js0JcMT/CoHJrBmvjesfOuFhi/uZ/pXReKIdV8NSy2mrPE8sO0fuzuU7hkHpx9K5P7dDKMscNyOR1q6VJr3rCq1Vtcuw3llEu1ZQB9Dk07+0bXH+uH5GsyW6iAwpZs+gxgU4XsPy8H73Py11e92MLx7mgdStAv+tz7BTUIu4VkE1o8scq8gqpGD68dKoyagN42RggDByOtTrrDRHdHEBjjrScZtbApwXU7bw54tvGkVL62lbcdpkSM/OPRh/UV6DY6YupR'
'~$b64_sahne += '+ZbXURH93aSR9cV4hY6rd3155TSFAwLcHoQM19BeDPAr6FDDdHUnuHciQ5QgNGyD5CM4yDk5H0rklz0NVpfobclPEfEr2Kh8M3HaWIn/AHTSr4WuSAftFsPYh/8ACu58hf7tNEUZJUFCR1AIyKj67UB5dROIPhm6XpLbN/31/hXLfE7w/c2fhCa4lNu6pNFjYxLAlsdMV7B5C/3a434u2yP8PdVZlOYvKkX2IkUf1NVHFzk0mL+z6UPejfQ8h1K2eT4TQXXyrGl6sRGec5J/rWn8K4LUeHr64vL60s7dboRl7hsAkr096zRded8Gb2JnDGHWYcD0DKT/ADB/Ktv4PeFIfE+gXzSyxoLe7GFe3SQEmP3/AJVpKq1719gVCMly99TrbzwZpXlW9413'
'~$b64_sahne += 'YorFXim2lARkEkEkD7uTUui6Po+tPLNpGrNdrAQjsqvhSeQPmODW6nhC+8lbebX55LdePKECAEen0rY0zRrLSYtlrBChwFLJGqlgPXHWsZYmXR/h/wAA0jhIbNP73/mYZ8HxnG25m98qtXYvCtmkW1og7Y++xOf0OK3ePQU4H3rN4mo+ppHB0Y7RMUeHLRVA+zxcHOdvNMHhiz81pGhD7jnBJAH0AIrdyPWjPOM1Ptp92W6FJ/ZX3GInhqzQEfZ4zn+8CcfSpBoduqBPIi2jn7gz+eK2M+5oIOQuSCRkD1HrSdSb3Y1RpraKMv8AstODsX5eny9KebFi2SGJ9SasXGpWVjIsdzfQxM3IEjgd8VGfEGmCeKAXsLSSuEUKc8kZHPSoc+7K91DfsB/u'
'~$b64_sahne += 'U4WRH8FXi/OM8+lMaQY5IqhlcWhHYCl8jHUgfjRLdQp1kT8657xT440/wrYfbZ0eYFxGqRYySe/PoAaLibS1Zp6zrOneH9ObUb+4C264AKjcWJ6AY6155qPxrEUzNZWEb2e/CTPuLFcd17Hp+RrzTUfGF/qRvWHkwWt5IsrWsanykYdGRSflPJz2O48VhedMCSHCkHBycVSg2cdTESfwnsF18U5LuaCZ5DaLFHuKREjzG7/h7HpTNI+JLwrvtXeYKGZ4LhxtUsBgg9Tg44/lmvJDMdwIXzD6mrECvcvGN3lFn+YN1UCs3Q15r6mXtpXufSsXi3TXt4pC4O9AxIxg5FRXHibR7mFoZgXjbGR0zg57H2rx7TLq5jdIGVZEIzuDc/lWoWGfvGsZVZJn'
'~$b64_sahne += 'XGpzI7LUm8KXw/fWkhUDgKxAHf8A+vXj/i3xJaaju/sbTvsdip2ebM+6ac57egGO34ntXWTxJLE0UuGRlwynkEGsqfwzp90QZEdsEcBscAfd47d6qGJf2iZpvY88kWRo1kkV1RvusRw1Q4HUHjPatTxFfi71BoYJGNrCdkUe3aqfRf6nrWZtJHNdUdtTnY0urIykHNMDu+1Scheh9Kd5eMn8KXZt6dD1q9BDApVgQSG7EU6MFWBXginkbmG0cd6MYP1Pai4IuJNLPuHAO0HjrkVWkycYBYnviny28yqoZWVmGV9xkjP5givTvDPg7S/EmgRatd3twbK2Rt9jAqoUmUfNuf3+g4I9Kxb5djWnTdR2R5eUx17VGM7if0rrJ9BN5pi3cKRWlqz/ALku'
'~$b64_sahne += 'SWn65KjrtH944z2rA1K0Frdi2hZpSAuWK4JJHTFKFVSfK9yJRa3KwhEqkd152nn64rejvZFaMXqi4KRgK+TmVQMDJ9R0/AVhBmLZ+6w9uhrQs75XhltboEDG+NwOVb/69Oav5iuakOqR2wLIxByQQ65O2tA67Hc6fLFukjkZhsELbcqAPvcc89q5vyy7Kdyn1GaeAYV2fu1J7Zp+whe9tTJybO58OX8l7AtuqSNJEpzgliRmtaVpIW/eloyf7xxXF2MtxY2TLFAGZgN+0/PtHOR6itCO2u7yBZYHhdWXcrNnBH51g6FO7cpWOmE9LG9Lc7oZNsqN8p/iFZDkgDFRpYXkDq8s8DRjqFQg59KfJ2r0cFCEYtwdyKjbeo3cfU03uaWjFdpAUClzjiko'
'~$b64_sahne += 'AMmlDke9JRQBKHB9qWoeaAxHegCak2gHIAB9RxSI2etOpAXLfXNUsR/o2pXkXsszY/nVkeM/Eo6a7qA/7a1kP0poqlFdhOTRtf8ACa+Jv+g7qH/fz/61FYuaKfJHsTzS7nX+FLzUvD8bGS7EwZdvlHJjAH8QzyD9OtdAvje7UtmOEg8AAYx7+9cqZFQ5yMU0zKOdxI+lfLuqz0I6KyOmuPGN3cLjfJEM8+U+0n8cVjXU9veEvcfbpgR/FdN1qh9oXAxkjr9KYZwBjJOT+VCxE47MHruWRbaUj7jZTOvo85H8hV62m8PIQJ9H6f3ZGP8AM1kNKOvOPpShgedjZHXNP63Vf2hcsV0OxsdV8I22W/s2JCOhaDeT+ecVpJ4v8PQyo8UKo5GPMW3UFBnp'
'~$b64_sahne += 'nqPXFed7en3qRuM8nAqXiZvcpO2x6nH4v0qZFkN4qlmC4c/MM9CR2qW38SabdT+RDeRNJ/dzjP515KBuOARS+XuBOcjsPel9Yl2K52eyLf25IHnwc9P3g5+lSCeJsYkjYHphgc14wsTYXGR6c8Zp8ayxurK20qcqQcYPtVfWH2HznsjSqPSozcrntXkq3t6Dn7VLzz9+pYtXv7Ygi6ZsdFY5qvrHkHOeo3OoW9nbS3NzIkUMKF3duiqOpr52+JPjKLxdrons4porOKMJH5q7S4PJbHbPHvjHtjs73xvqAs5YWVZPMjK7WCDGRgEgn9DnrXk2padfy3BuJ7mOaeU7n3ON5PTPHH+eldVCUZbnPiJNqyHpqMryxjzOAMDJqbTLi607Ug8EoXyyWUt9'
'~$b64_sahne += '08YyR361lppGo43R2rMVOQyMDz+fWpXOqWhD3ELjaRgsQTz9K3lGLVlY5FFo3bvULt4C890JnduCe/0Hr/jW/wCF9btopkaxtry3kjww2yBG3AdyByPwzXGXd5F+6eHhiMMScZJ9f5VFBqU7TPsmeNzwc/eyK5ZUuaNh81nc9fh+J7WkxE2p3BEfyyJPGCxbOOOOgz27Vv6R8Tba8CJKE4IDSBuDz149sV4fLMZYcvK5lB556j1qaxurO2xg/PtyQx4PtWTpNLRs0jXmup6v8YAvivwxbW+hv9uuIb0SeVCMsw2spx+Yr57uLdknLsTHJE3zZHQjqD+RFexeH9dRdJlu2jYQxOCrIdvlNx6ckYqK98P+GNSuJRfW8nmXSKfNiJj2MA2QDg9S3PHO'
'~$b64_sahne += 'BVUsZy3hVjp5Fuo2+ZHlMkAzlfunkfSo/J5q05CuydgcCo2PNdR2MZHDjtmpZA3kSKcIAhOT2FT2e1pQCeO9JfwyXWn30sSgqFVM+ilhk1L1di0rLmOw+Dd9Z+Gb+/1a5kcPHYyCIFchnOMAgV2M3xovWjZF8ttylf8Aj3A6jHrXl+hN5enXeGAxHgevJ7U0n/Oa61Qi9WcbrSL+pu02kvlzKfNX5i24/nXPiJs9O9a0xP8AYcuM/wCuXOO1ZIY+vavQjsefPcXymK9DxR5bencU0Ek9TTi20DIyPTOKcnZXZKV3ZB5Jz2pfKJJHFMjuYmTcIlUgnqx7UyK+BkPlPbMw7ZJNc7xMehusPLqaWkgQXsUsjoqAHJJ9RX0Z4E8eadrdhBYy3sIvYkCA'
'~$b64_sahne += 'E7fNUAAEZ6nsa+YXCyS7y5TkN8q5NW4rqJIbdDPP/ozFoiIlyMnJ7881y1p+1Sv+TOqjH2bdvzPsVDh15P3hXinw4tI4fiI0ixuH/wBKySD71z2n/GvWtJ02K2n1KSTyflE0sCM7L2DE5JPvXa/Dr4vJ4q8QLpjxK73Yy0ykg70TH3emCB/npXPCcqalG25vJRnaVz1FTN5r7gvl/wAOOtc18T4UuPh9ryuWAW1Mgx6qwYfqK6wR5Gcmuc+I8DP4C8QKis7mykCqoyWPHAHesofEjSWzPnKDUoovAGr2DAiSXULSRD1zgSZH5V6l+zqc6BrH/X4n/ouvFJLXURbtbCyvQHcOUED8kAgHGPc167+zwNQs7rV7S6sbyK2lRJBJJCyKJFOMZOOSD+ld'
'~$b64_sahne += 'lZe6zlov3ke0AUuM9qeSg7U0yD0risdggX6UuxaYZaY06jqRTAnwg60bkHQVTkvoU+9Kg/Gqz6xaIcGdPzo0FcPEHiW28O2q3NzDPIj7kTyl3FpMZVMerYOD04+lfP2q+KdYm1a71Tz7mykuml/0YzM4iVwA6ru6Z2j0xivXvGusaVd+GtRtrqX908JIZBuZWHKsoHcMAeor5+ur77UoLMUkT7xOMfQVUddjjxMneyZp3vie7n2x293JEu0g5xyc9ff8asaf4rmiDRyPLLx06AN/ex69K5ddsp7cnK8ZzUkCiOdpBwmfug/pSdGFrWOTmZ2UPi/XpL9Im1WdIYQNoZsBMDJI9u/5V2Vj4te6sg8s807lirSHoze2On0ryC4llhhKxPuM3V+2OuK3'
'~$b64_sahne += 'PDfiSPTLH7NcNvZmJIGcKM1E6bSvE1p1Gnqz0F9WllXCs3Poa4/x3DqN9HDIk88tujDdbgdDg/N6n8eK27W9tr2Iy2solQHBwfun0qDUbCe8TCXBQdOainJqV2dEveR5rJNtfBOSOcYyKT7YH42xNjoxGTXU3fgycuGhmDMD0xtzVKfwVd583YuckkI2d1dynB9TldORiLJFI+1iqg9ccZp5uQr7POkby/mXnkVqReCLuVclGQHruODU8Pw+vJjkzBeeCeoFDlBdRKnId4W1f/TDHcSvIWU7F25J55xXaLGzj/V5H+0MEfhVHRfDY0hAqrFIefnK5Ye2c10ENiZjny2z9a4qqUpe6dVKDSsZxtyRyce2KSXSZNStprWHzVaRSvmJ1TPoa6CDSFU5'
'~$b64_sahne += 'cbh1xk1oRxrGoCxAAelEaR2QwzfxHkt58KtZa9uxbruhii81HYjMzHny19+xJ4qQ/CTV0S3kluLdIzF5lyQdzQkdVVR9846e/FetgjupFL5gX+Jga3uyvqlM8E1+RtcuJrnTNLlt9PsIEjwsePLjHAd8cAsck1lWml3eoW95PbRbo7GLzpzuA2rnGeevPpXtEsMFv46lScq1vrOnGNo2+7I8ZwQR/uHj8a55fDdt4QuNV077QJotW0yUQNKuBvRidh9wCpz3watM5p4Z3u36/ocl4V0KLxOYdLjt2gu/N8yS9DEolvg53LnBbdgDGK9C8S+HfDl5oyWPkxwX1ugjjuIYNhyvGSoOCp+vesTwpaNBbSasQYJtSyzJHwoQnIAHbPWtcgjoxH/Af0rn'
'~$b64_sahne += 'q1Xey6Cg0o2sc7YaTZLfGzuEaZrFkngkYn5lYZKsOhG9SQPeqNiJbvXdU077TIunTXBnnjXkSkHoccYJ6/TFWdU1I2GragsZLXEttFFCqj70hJwMfQ5rT0zTE02zgg2DzI0wzDuTyT+dKUpRXM+pG7LN1CLhEXI2jqNvQe1YWoabENT+2AO3kxgrF5fcdwfXvW+VPY55ppU/xD/69caVm33Bq55zc2pSaRmU5kO8HpjJz0qB43A3DPHQ16RNaW027zIImJHUr/nFVbnRLGe2FusYij37jsGMnGP612LExXQy9kzhsPKMqVDY4GDSxWt40mBA4fpyMc+9d1YWMVpAFZELnAc7RgkcZ/Hg1cLE88fWqeMtokJUPM5bR9K1VJ4ZpWKRo4YLIOQM84/z'
'~$b64_sahne += 'zXWxhI1wqqgznAGKiZyTjmkJP4Vy1Kkqju0axio7DrlwY8D1FUpOTViTjGc1XbqcV7WBjaijGo/eG/Wj8aPrR3rsIAdeaUikpRk0ABFJ0p2cU04oATrS0CgYJoAWM81KKjT71SGgBknWkobk0lXHYhi4opM0UwNw9QMmkYAr3HuadtAGCVHrxmlOQD8wBA44618aeiRKAWHB+hpyjjNOB+YDI9cdTS/KWyM4znGaLCDaoHAPtigZx6HpSbk47ADmlDrwccfzosAqKzNgsR9TzThGSAQDTDIcccfQ0gkPPJA+vWjQZNjuWXjtnNBcA5A5z1qAuCc7wMdKbuzhc8+2aLgWBJ9RTJ7hkTfGgfttHWm+WzLv5weuB+dIsbOwCK7MTgADOfypcwFG/vL4'
'~$b64_sahne += 'xMtvYu8g7Fgox/jWFLY+IJlk3q4ZQGT/AEjIXkdMcGus2u7qqo7seAAMk0kkUiZSWORT0w64x6/zrSNfl0SJcL9TgrjS7r7WsdxKjICNzrJvb3yAcg9qqjRL4qXW2l24JU7eoB/OvQba1t7YExQIhPGVGCfqamJ3KdoI/E1v9ba2RHskeYpp17K5WO1nZl5ICHIpbm1lsmNvcoqk8lVfJ/SvS2QbyQoyR16H86878VTRnxDKAksTADcXHU+o56Y6dK2o4h1ZWsZVKfLG5nrIiR5ZcfN90CprMQSyL54dQWy2Oo96rCQoevB79z+dTFljIJlXgZroaZz3H3luiyNElwojzwQc59qpeVLFMMzpszzkVp6fKYruKbCTK/ybZORz/KmTov2iRmeNEycg'
'~$b64_sahne += 'nAA/GktHYEa+nar9i0a4tYpg8lwwLNtONuRkDjnp+tHiXxtDodki28cVzdOgKM6/KvOSSvcdh0ziuT1DXbO2Pl25MhThWTgGuT1G+lvp2lkkJLHv2HpThhFJ80kaRv1Jz4gvmcuXRiSTjYMUp8QXh6+V+CVlfOO4P1FSxRO55K4rs5I9jbnl3N2z8SNkK1sSx4LI2P0rsNE1XSrm3NjeNLaxzKVeRh0z3z61w1hZ/Op81VPuM10tvZu8YIlhf1+Uj+tYVKcX5G9OrOKOstNJ06K2ma0mmuIRGGb5sAc9CQuM9OlQMumkKRY6irMRhchgRnHXArM0nxDqPhmbdGpmtc5kgJ4+q+h9/wA69K0TV7DxDYi7s5VY4+ZD9+I+jD/Oa551alLXdGXJc4S8'
'~$b64_sahne += 'eKK0a3ezuLdJ2yCQcsFPXn6YrOS3tSgYtPu7qAMfnXeah4ZvdWunN1qQWFV/dqiEkH1Iptp4CtoGVri6knGDlAu3PpzW0MdZasylRbexxlvbaWSfPe8QDGCgUkn6VaOl+HJo9p1DVI3GSpNuhGf++q6m98C28kIFtKY3UHBYZ3N71lt4F1CEJIrwynIyoyMevXqK0WNUlqxexcXdI4XUtFuITss7z7ZCynOU8s/TBJz+dVrLQZpLuNXl+yDBJlZCwQY6cd/avbzoWmT2wEunwKXQD5VwQB2z2xWVfeBLKVSbOaS3Ydn+Zf8AGso4yD0asaOEjg18M2TuscPiW7kcnG0aYwP5l6RfDFjMv7rxHfF89G004x9RIa7Ox8LazY3MQS4t1RJN+9TkqSME'
'~$b64_sahne += 'gEcnHaunjsoVyr20BCP5ikLghvX2PJP4mieJjHZXHGMnueLXHhS+a5aKGSW+hXBVkTDvuHy4Qn+vTOK9G+DngqTQ/EC6/qV1eab9m3JHAY1zOCmCWG7KjJPykE9OldQlrDCNsVvHGMfwoBRBbQW28wRLGZDuZlXlj6k96zni+ZWSLjCzuemjUdNkOPt8zjsC+3H5CnLcaPlZA0bburMxOPrk15skjK2ckjHTHGKmS8dCowG9qw9ozbnPSP7X0y3QlbmNAOmwdfypja9YMpLXTZXGQQTjNefRyOxy4YY9DU6SlN3+sH8Rwe1HMHOzuDrWnkti4Py9Tjg/T1qGXWLUELGzSEk5x0/OuTEx4JXA7/SphcgHbhskY+lFx85sTayUQMA3PTjvWLfak9yx'
'~$b64_sahne += 'ZfPidjyueKV23KQcYHbtUEluSQrISCM8DpQS2U2bcxZ2lYDkAt1/Cqc0mzKq+efStJ7aIMDIuGHqDwPWqN1LIm8Q6ejAkIC7YPX73+ee1Frks4Lx7qV7EFtyPKteDkHJmP0HRR745PeuGM8R5J/Ou28UQ6veDGoK0EL9EiYFcLznHPr1rlRoiFsi4yvO0Fef89K7qdL3Tjqash3CWNChGV/UVIjLJyCowOme9MuNNntNrQbpI2IGApJHqeKU2l1JCjhSSACybSDTdJmbTJFk/fAK654PNXbWKO5fzS6xAMHJ27ggzzx3qgtjcyK25THuP3GGePrSrZypKwSQRjbwrHaT6j69xUyptK4kj0m10Wxt5/t1sShkUbvLPySD1x0rQKbQcFsCs7SNTtLm'
'~$b64_sahne += 'ztrfafO+zqSW74GCatHUIbW4YSPBsAypHBxwOeetedKavZnYpRWxZ/dFQMdcDk4py26uDtb5c0W15b3Pm7cfu1yTkbc+hNPtbuNpnWcMu1flRFznHOc9qmNWLdi4tN2uKLQNx8zVYh0zP8H4mrSXtpEsYE8YaTGF4yPc+g+tXElLKHXa6kZBB6iumMUzrhQg+tyrDYRRdVY/XpVpVjUYAx7UvmH+6aXzF7nH1q0kjojFR2Qo9ifzp24/3v0qN3iRN7Mqr3YnA/Oq9xe2drH5k1xFGpGQS45+lMbaW5c3H1H5U15/LXLAYHvXPz+L9KRiI7xW9wDiqT+J9Pu2KyXe0f7QIFDjLsYyxEFs7kvjZl1HSPOsji9sZBdW8gP3WXqPxGRXD+LvEsfibSrU'
'~$b64_sahne += '20ZaaNDcTkZ/cDG0qPqT+WK60ahpLsMXcXHq2M1w9kI4m8S6dEUCtGzRlTkbVYnAP0NVTvvJbHHUqObO9tWQ2Nrsl2gRJn3G0U24njtYJJ5ph5cSF2+g5rN8Nzm68P2UijgRBDjkZHH9KpeKpzILXRoziS9kUNx0jzz/AJ9q5/Z3nyk30uQeHdOae4k1y9H7+4JeND/Ap7/XGMe1dENgxhz17CgRoqBVIRVXaAB0FNZO4IPp2qZtydwQ4oOuMn3NRbeO/wCNOIC56U0nuO3tWdhjSnTBBFIVypPenbWYA9OKFQNnrx2pcoEe3jvkdR6UFc8gE1LtBGM/nSDH97OPSnyCItvqOtAU+hx9OKmCcjsc9cdKdtwcgdqagBUnUIVGcjGaq5zk1Zuj+8Ps'
'~$b64_sahne += 'MVV54r3cOrU4o5pathR3paAOK2JDFL0FJR160AITzRinYBpoPNABRnFFB6UAOT7wqQ9KjTrTz0oAjPWj3oorREBRTN9FFwO9fTLZxgpx9TUD6PanIG5c88NV/BJ5Y07Yo7V4LpxfQ9/ki+hlNo0eMLK4B68VGdEJ+66nHTIxW1gU1nUcdfpzUOhDsL2UX0MVtHuOwjI+tRNpdyg/1IOP9rNb4Zj0j/Olwx6kD6CpeHiT7CJzbWUw5aFufbNR+XjIKtkeo6V04hTOTkn3qDUbuDTbZruUDy0GGAwCR7ZqHhV3FKjFK9zitTvLixmZ4mjk4GYnX8sH1/Ski1yJ13bHQEA7cgEHp+Wa57XddS9103ttE0LSY3IZM5HT8OAOKovemZJUEJK5JDKQME9R'
'~$b64_sahne += '7g96l4c8udazfKejaLdhyPKkjRg+4ITk4xnp+H61rXGqi3uiqRQ7NvUcZyMfy4rxmDVb21mUxO7EfwMckYroLLVTcyq0u5Qx2sok559BWNTCa3IU3ax31jIr3XlJEJCwOSj4UY5JHpjOKs6neRbjbyTRzMhK+ZnJTjv6/WuRsJbiWcxQ3SqFYDyXYDeCeQH9a1Z0tpbkR3dszTIuCFJQgdfvcZHvXNKklK7K5mdC2kabfxSNZ3DpKACE4IPHQ/jyTXK6tcT6WrDymlcEAIhxkkgdce4q0b17TSzBYxxoSWd3dgztjOOmRjtip9PuotVsQk2GnkRGyi7TnORx7ipinHV6o0VRpHNa34huLG8FnZ23nygqr/NlQ7dFGOpwDz/hXC387X95JcyhQzHo'
'~$b64_sahne += 'oA+vPevWZdCt/wC2pFNqokJaRlGACxXBII6kjP8A30elcxrfgfVNS1WW4tdOhs4H/gWTdyB6cY7DA4FelhZxWy+YnGc+lzhZpHCBRnp+tRSX0cKqXZsr/DnNT+J4Lnw3L9kukVLhk3hQc/KTwTXJTXbMSc5Pc16lOPMrmXs1fU2LnxE6fLCAuOmO1ZFxqU87FpJGYn1NUy/OaaWJrdRSGlbYe0hamUUUwADNSo23tUQOOlGSKBmhbz4I6jFa9lqLRHAY1z0cuCM1ahmxJ1681DRaZ2EF/G+A4yT3rT0SdND1IahaIhfaVZCxCuD6gd/SuKFyVAINXLfUmX+LkVlKF1Yu57BZ+ONOuCBcxyWrHrld65+o5/St+1vYL1BJbzpMvX5GBFeL2upJJgMR'
'~$b64_sahne += 'V+K7WEmeOR4mTkvG2D7CuWWGj00Kuev9aTOH525HNeb+G/iPKkxttUaWaJjgTgAmL2P94e/WvRkljmVHiYMjgOrJyGGOD+Vcs6bg7Madx/BwTuHOacAGzhz1/GmFWIDBSV6g45omdYIw7uIx3LdqgY6QkBiCCccAjvWMvirTvNa3u3FvIo+YsflznnB/xrC1zxpdWcs0ds8YRJGUOFB3L6c9O/Ncq+qyxTrfxyIZuQRtyACPTuMcVahJmE61noeqQ6nAZPKlZST8wKOGV1PQgjP+c1PNKsZYBkDDpluce9eV2OuNbv50WFLMWITpnv0q7feKri6xLFGbdl481gHU/UDp6Vm6VRPRkKsz02zVJdhdmRGGAUOc89BST/uJmRG+UH5dwAJ6Vx1n4vvL'
'~$b64_sahne += 'uIJHbp9oQh9ifJj8+lbMHjCO7iig1C1uYZVOBIy7o3/Fc459ay/exleRaqdzWW4xnLevSpY71t+3sKgjNrISDKwz03YAHGev4UkQgnZlSV9u3hsfqP6V0KSZsnfY0kuRnOTx/FnNWFuz349eOtULex2bsys4PQAYxU5gbopIGe9apM1VOfYtifcykRhucE9DVhCG5MR9cg1mLBIrcBCuc8mrP2iZMYiQge/NVyspUZ9i75atnCYx0pjWh2jaB26mq322TuQh/wB2l82Q/wDLRvwp8paoSFl05bqHy7m3jkX+6/OazZfB+htw1jFHnklWI5/OrzZPV2b6momhRjnAz61S5lsx/Vk9ygvhHw/Hx9n3/wDbRjTX8J6ASCtlJwc8SHn8zWj5e3oaCWHU'
'~$b64_sahne += 'VfPLuxrDU+xiajpWi6fCXGjJK2CyopYlse/b8a8wvpft93PdSQR28ZYhVC42D0x6V6l4mE0mnr5L2yKsgaTz0JBHscgL7k8Yrym8vDcmSNmO4kncTnJ+p61LbfU4cZGMWlFD7C9a0dfnYRFwSQPmx7frUcs8Mc8zB3n8yQFZJT9ev6VU+1E/IQc55wMnFRCPypFEzEoTnAPJxS5dTi1NWLUTa73MplMjh3znD7ema1z4snu08tI9odtuVYg4rlZY8xOUaRX3cqehHtxmr+hmV5cMBGq8FuMDP6VEqcWrtBd9Do9MuLe4vJrq5VlhaQHyt3UDAPTrivQdM1L7bYQT45dM4B7V484e3tJZZ5ngZWKovQ8Hoe3Suj+H9/czsbm4uURFAjjV1ztXPO3n'
'~$b64_sahne += 'jJ/PFQk4arY6sPWdN+p6OLnI+45PoBWVquvz2ETyJp07hf4iCFH1qTU9WazgMgiLgqcbeP8A9VcLqXia/mlKPOwVD8uDjI/2sda66UHJnTVxTS0JdX1VdUbH2UwZ6gOTk/SsgxY/h/M0ye+kuXaZ2JYn1zj86BdEHHXP6fWu6KSVjglNyd2O8v2P50/aMfdP40xbpcdMnHpVqGW3nYCZ/KJ4G0dfzPFO4kU2UH+GsUuq6rNGCAJMoecckf411c1vaQxlmvgzbiPLTBP4nOKpyR6YMuxd5c8ARDg+paoumUtCvot9qemWgtxNsVWJUKc9aXTr+a/8QHUbs7REm1GcFQP88/nQCW5VHIJwDjqfSoWuPlyATnpmpcIsOdnbHWNLGM3q568ZI/lVVtes'
'~$b64_sahne += 'lY4dsZ4Yrx/jXIGVj6AHp/hSwx3Ex2IpLHoMd/Ssfq8FuV7VnRx+I4nkYOgRM/KSasjXLFFLPcID0H8R/SucTRr+cfLCeQDhhjB9K07PwsylHndWG3LIB0PoDnms506S6jUpMvLr1rLLst0luM9cJjH51fQysAWiC+27OKbFaJAFwMsFxuPU1L0zjH1xXPLl6Giv1F2jHIGPSkyMfe+lNYgnr7/Sm5wcc/SouMfwe+7PvRg4/wAKjMhA+7wO9RvJnABYZ4FJsCKc/O3OeahxTpD1por34K0UjlYUlLRVAJ0o70tBNACUEAUdaDzQAn0pT0opeooAWPrTm6U1O9K/SgBgobgGimv0rQzI80UUUXC53A1eM/xp+dOGpqf+Wi/ga8ZGo3Y6TyfnThql'
'~$b64_sahne += '8OlzJ+dfMctX+Y+h9vD+U9nF9Eeq7v8AgVPGooo/1f614v8A2zqA/wCXp6cNd1Ef8vJ/Ki1X+Yft6fY9oGpR4+6aP7QjPY143/wkuoj/AJb5/Cnr4r1Nf+Wop3rdx+2p9j1u81KZIs2kMc0hONssmwAeucH8q5fWF8XalCY0l02BSpV1ikbDg9iGGPx4rkB4x1Jf41/M1KvjXUh/Ev50r1vIzm6U9G2SL4J1pXjm8uEyRk8GRTuBH1on8Ia3tXbbJgdo5FJ/LPShfHOoDrtP41IPHV53RT+NHNW7I5/quG7v+vkVl8Ma6GAOmS4Gedyf41Xk0TxFayLnTLlupDRqD+eM4rTHju57xj8xTl8d3H9z+VHPV7IX1PD/AMz/AK+RXi07Vb+L7PcaVdR5'
'~$b64_sahne += 'H+taM7g3aujsJtSsbSGK8FxcOOR5keSgIxtrJTx64+9Fk/SrCeP4gPmt2P8An61lNTlpyj+p0ekyRUuYEZ9kioRwhiY556YAotb+5t4oWigmQAg4KEbQOBSr4/tTz5LD86X/AIT61J4Rv1qHGX8ofU6f8/4G3e3kl9LFNFLCsyhRGHbDOR+gHX+tXLPxNFHHMdQxFJC7mZf+eagdB69K5pfHtn3VvzNZHi7xpZP4a1COFVEs0XljjP3iB/jVUIzjJRS3LVBUk5Qqf1955l4u12bxBrl3qMx5mlJA/uqPuj8BisQmnzvvYn1Oajxk4r6BaI856u7AZoyaVutJTuITJ9qPyoNFMAyfalz7CkApdtK4Dg4H8Ipzv91guMd81Fil7EUwLTXC7Rww96fD'
'~$b64_sahne += 'cKeN4H1qruzGPamocZNKw7mpHetH0YEexrV0/VdiBJecgtzXKD71W4Jjnr7VLiNSOoieJlCxkA+1eufDDWP7T0JrR2LTWL+Xyf4Dyv5cj8K8Q08tkvk4ArvvhRqf2TxFNEdxS4t2BAHdSGH9a560U4u/Q3oWc0mexqnHOPyrG8XWaSaLNMsscU0AEkbOByRzt/GtEalEOz/lXK+Jn8Raibi0sfsxsZeAZHCuVIGR7YI4PoSDmuFTpdzurUUoO0bnm8t0WdsEMcchh1NRlIpTvKqMDGelb58D6yVZhDabyRyZh/hTX8I66ylVs0U5+8JVwapVIdzyHh638r+4x7WSJHQbONx9jiunktdDOl7ggjuigbztx+8Pb3xzxVKPwprIjlD6edxHB8xP0560'
'~$b64_sahne += 'lv4f1r7O0c1pcgHoAoPP51E3GVmpE+xqLeL+4j03XZLSOaAMXiYEKZIwxB7bQ3A70yfxRrHlRwrOscCLsKxxqowe+B3/ACqSLw7qpRjNptyhA4Yrnb9McmqdxpGqy7EGl3QC9WETZJ9+KpKDd9CfZ1FumdZbast8iyQrIVgThCdzEAdfrzWz4Snh1WOZZZWSaFhHt3AFsjOcVw9lBqWkXKGSyuNrrswY2xkj1rtbGOPSbS2WWINJJIZMopDg4GeR+HX0xXNaMZa6o3paS95HWqpjAGMgU4OGpqSCZFdeQwyOaVoz1yq+5Ndt0exzRXUk4oqBThsNOmfSpgyZ2ib5qOcn20F1FIBGDUZiUcqxX6dKkJH94mmFkHJxj3pOZLrxGGRo+oDD2pVuEbvz'
'~$b64_sahne += '6UhmiHAKYH6UxrqLnDKcenajnIeIXYe86JyTUTXcfXkjGcgZqGaVJEZQRux0Nc/rc0tpYTNBK6OBiNwOhxx14/E0czbsZyxMuhyHjnXrzUdRS3azmtI4slVkODIM8MR271zVwxcZYeWwGc54zmoLm5uPNEkzSyTAYLMSR9B7c/SoRdrJ8jh255Pc1vy2PLnJzlzMutdBFOwbnIxuA7UilmQSP9/Oc46VWa5QNnIQgfc7VLa3YBYITuI5xzQ12M/MnhlWdcuWBz0x1/wqUXKojwxKERhtJxnPtVJQ8GXUFgx3AZ6VYiAdm+cZPQkfe+lRyg/IszSLMihlJYDCu3p/nvUcW6NNsM/KnOP8fSms9qiF5GLSjACgcEd8nsauWuxpFVBG0TqSrEgEDuvu'
'~$b64_sahne += 'f8KLWQJGrZR6v5QM9tJc24GDGJcnp1HY1qSaHZagoni86AnhkKnII9QelXNHkj+xLFHwsICjAwCD0q70wfm4981CqNfCdUYKxgzeFMRDypWLjPLkKKrP4ZugvySxDHB3EjPoQa6bnOFxtPftS4wcetX9Ymuo/ZxOV/4Rq+AB3RnJxhTkgetVJdG1CJ2X7LLIBzlRkEV2mD9cD8aXoeKpYmXUXskcILS63BWhddwyMjt/n+dbNp4f/eK8zfu8c4b9OldAVB4YA8dwKXJwcAYHcilLESewKmkQCzszEsTWsTRqchSvf1qKTS7KblrdQeOVyKtsTnqp4zxyaMkc55rLnfcuyKMWh2UQI8lZDkHLgE/h6VPFY28CkJCgzgn3qbtnP50jDnlhmlKcn1Cy'
'~$b64_sahne += 'FyOSKC5+oxmmMR/e96TZk8k4681Ax5J/iOKaxB4z/wDXpPLCtn1pH+Vsjqc9qVwDavqAT0z3oLBccH8KaRxuxggcCo2OMDjoDg9aTYDndWB4YH6dKYGVDkAgDt2FLyzdTjsD3NMMLDLkvg84PIpRTlJIHsRPyabTj1puMmvozlDNFB4oFABnFFGKWgBDS9aTFLQAlFAPOKDQA9KRzSp0pHPNCWomMpj9akqNuSa0JG0UUUCOFI54oz710J8E6j1861H/AAJv8Khk8HaojYU28mOpD/4ivmvbQ7nr3RiBvelz9K2T4Q1cLu8qA+3mDNQHwtq//PiDzjh1/wAaftIdwujNJ/2aXPtVyfw9qdsu6SycD1Ug/wAjUKaRqEhfZaSts+9x93jPNWmmuZbC'
'~$b64_sahne += '5kQED0oGO1IyPEMum3PcjFG5vQcU7BdDuKMD1NNyT3H507B9qQ9A2j1NJtH940FWxR8w64AoANo/vGlxj+Kkwe2KMN7UAKP940EZ/iNJg+1KBxzQMAo/vkVma+yraxxliQ78g+gB/wDrVp4xXO+J5ys9vH6KW/P/APVWtFXmjOq7RMTGNwPUUqHqfQYpjt3zTojuiP1rtvqc1gooxRVXFYKKKKVwsFFFFO4rBS4pBSnii4WBe4pqnBalJw2aaeHyKVxpDulORsMAOKYWzgetL04B5piNixv0Cm3AJZxjd6VteH9Qn0u9FzCf3gUr+BHNcnYgiQyf3RXSabIPkfp1BrKqvdaNKbtJM60eONSB5P6mpl8d356lfzrnvPH+yfwpPNTuB+VeZ7KHY7vb'
'~$b64_sahne += 'T7nTDx5edwP++qenjy4HWMH/AIFXLb4z/CPypf3Z/ho9jDsP29Tudcvj+bvD+oqUeP8A1gP6VxZWP0o8uL/apewh2H7ep3O5T4gxqeYj+VSj4iQZG6F/wrgSkfq9IEXszj8KX1eA/rFTueir8QbM9YWB/GpV8e6f3DD8682wv/PRvypQo/56Uvq8BrEzPTB4701jyzD8alXxtpZ6ykfU15fj/pqKXB/vqaX1aIfWZnqi+MNKb/luBj3qZPFWluc/aVz65ryUhvVaMsOcD86Pq0e4/rMux7AviXTmAH2of99U8a9YN/y9Kfqa8c3tnpS729D+FH1f+8L6x/dR7GNT09jnz4/zqQX1kTxLFn1zXjPmN/tUonlHR3H4mj2D/mYe2j/Kj2f7TaMPvof+'
'~$b64_sahne += 'BVWv7Sw1KExTPIF77HwTXkYvJ1/5ayg/U04X9yOk03/fRoVKad1ITq03o4I9Ck8EaDMu1mu8e0+P6VSl+GehSMGhnvovYSBs/mtcaup3a/8ALxMP+BVKutagv3b2cf8AAqu1X+cluj/IdUPhho3P+mX3Pun/AMTUI+FlkkrNBqt2inorRqx/PiufTxFqifdvZR+NTL4r1lel9J+NH75faE44d/YOhHwztuh1Sfb6eSv+NQP8M3P3NVjUZzzAf/iqyB4w1wci+Y/hT18c64n/AC9A/VBR++/mE6WGf2fzNX/hWsyj5dWhOB0aA8/jnpUMfw41CKZZRfWLFWDbCH2tznBwOlVU8f60pyZoT9YxUq/EfV0PK2rfWMUXrdxexw38v5m3p/hO906/SdLu'
'~$b64_sahne += 'F4QADHlgcY59jznGa2vsMu0fNGWGOd1cgvxO1IfetLBvrHUqfFG5xhtNsG98Ef1qX7UpU8OtrnVHT5+D8p7cN0pPsE558tcnrhhXOx/FTacyaNaP9JGH9anT4r2v8Xh+Fv8AduHFL972H7Og+rNn7HOCf3fPsRzR9iuT/wAsT17EVmp8V9O/j8PH/gNyf8KmT4p6Gw/eaJdj/duR/wDE0Xq9g9jQ7st/YrgceVIPwzSfZJ9v+pfP+7US/Ezwy33tL1Nf92dT/wCy1OnxG8JMObbWE/FDRzVOwvYUf5iLyJV/5ZN7/KetNMEoGdknqflNXV+IHg5ususJ9YkP9alTxx4Mf/mJamn+9aqf/ZqOep/KL2FP+YytrEDhs+4NN2ELhgcZzk1up4u8GucD'
'~$b64_sahne += 'XLlP96zP9GqUeIvB8nA8Rr/wO0cUvaT/AJQ+rQ/n/A575Vxxn09qTJJPP4Dsa6Uat4UY/L4msR/vQSD+lPN14akA/wCKk0hh/tBx/NaXtZfyh9VX834HLcex7DJ603fsHHJJwPautUaCw/d67oR/7aY/mtKbHSZmz/aehOf+vlRQ6vkH1TtJHIsrF87sKPTuaTbn5ido7iuwGiaeRhJ9Hbv8t1H/AI1Bc+Go5UkFu9ikrDIZblGAP03UlV8geEfRo5YQoWD7RxyCO1MlJWPBHsfzrC1LUL3SL6Wzlu1LxHBKAEVXbxBO4G6ROP8AYrtpU7SUm9DklF6o285JpM1hjW5M58xD/wABpw1tz08r8q9RV4GHspG115oFY660+ckREVImsjd86Lj/AGTT'
'~$b64_sahne += '9tAXs5GoTS1DBcRXK7onDAdfUVNWqaexDG5xS0HilpgIaG6UtNPNAEi/dpjdaf2qMnmnHcTFNRE09j8tR1ZIuaKSiiwrG1kgc8DP5+9ISobaWC+hHcVSGrwbsFbgLxyV/wA8U4atagYJfr1EbYr4z6rWW8X9x6PPHuXPlGTnnpmkZhGmTlB7c1UXU7JwC0pAP94dD+VJJqNqykx3MbuvQdMfWk6FTrF/cHMu5X1q/tIrVrfzGVyVIGPvHIPNc1rN/cWcpjgcoJVy2B14I/lT9Rt5rotciWFRGeI2m+YgHsP85qDxGpb7O4GcggnFexhaaVCUX3OapL3rmNcyyTKSzM3pjnFQwiT+IjGOmc07OOACD7il7etVe2hDVxjgqnyseWGeKlnvyqssabdr'
'~$b64_sahne += 'DGRyRimD76lsYB/CiQJJJuwcHGR60XRPLqVhcdCWIJ6AdTW3pGk4I1G8d44oxlUJ4b3NVdH0+2lvle6R8AblHbPqat+JGvZHEIBSAY2hf4vSuiHKlzsNUWJ7eDV4zPYnypoySY+gesJjcJKw5XHVW6g+lT6VaXNu3nQMN5LEcnJxjIx/Suhu9NTVEDggT52KyAkSfQdal8tS7W6K97uc3DIzSYl3dc8Hipbd21D5reFgvTGDkHHSumsvBuxC13J8wGCueAc+o9sce9b9no9nZ4McRcAkjdya82pi4LZXN4Qn3OUtfCt7cFXLRpGTghzgkeo4rh/Gdn9l1iW3YFWjAHXORjII9jXt6R7flXcFXuT1rxXx6/m+KdRIbcFl2jnPAA4q8DWlOo79i5qy'
'~$b64_sahne += 'OYdWA9aW3OUcehBpXHvTYTiQj1FemzMmpM80UUXGFDetFKO4piYg5opOhpaACl7UlITRcYjcioyaeD1FROakB6tUmcc1Ch+XPvT1yxAFXEmRo2UW9OONx5rVgvEtisUYDP0x6ViJcMgEacds1saZGFKOqbueT1qZDRs7cf3aXB9K3tCVGSVWUN9RWXMqLNJhQAGP4Vzug0lK+5f1ldirgjtRj2qVkVwyqcH1HUVF9nIBxKxJAx61n7JlfWF2DHtRj2qJbe834ZmAyMHAwRn5qvJAuQTkgdRnrT9lIPrESvxRxVoQIzfKG55x1oNmWBMeTtOGJHA/+vQ6Mh/WIlb5aUAGtCw0sXMpjlcoQu4FRkGtTR/CZ1Iu8kksUIYhXCj5selTOlKMeZ7DVaL0'
'~$b64_sahne += 'Rzm0elG0eldkPh4Gyf7SwM/xQc/zpsvw9cY8rUkJ7l4iB+hrLmRfMjkMD0P50YHpXUnwBcD72oW49cRsaj/4QHUsgfaLPBOBlmH9KOZD5kc1heuKOPeugfwRqarlJbWTnGA5H8xUR8HaqCQRbAjrmUf4UXQcyMPC+rUoIH96tG88O6nYxtLPbhY1IG4OCDk4GKhTSL+SfyI7Z3l279qkE49atJtXQuZbXKm7Hr+dG/3NaA8Oauf+YdcH8BUT6NqUbFWsLoEdf3RqboZV3f5xR5nv+lTvpt7Eu+SzuFX1MRx/Kovs8xGRBKR6+Wf8KB3GbjSbjTmVkJDKVI7EYNJjvQAm8jtR5h9KMj1H50nJ6c0wuO80HtRkHqopm0mjafSgB3yd1FNxF/d/WkIP'
'~$b64_sahne += 'pSfhQA7bF/dajZH2Dim8elKMUWAUKn95/wAqXan95vypPl9KXj0oABsH/LQj8KUMvaT9KYQPSjgdqAJNy/8APRaN3+2pqLj0o20WAl3H1FG81FtHpS7V9KBEu4jtRv8AqKiGB60cepFAE289iaXzH9X/ADqvwP4qNxHRjQBZ89x/E/50C5kHRm/Oq5cn+I0m4+ppWGWPNycnJNAf61AHbpk0oY+tMRY8ylEmar7jil3Gi4WJ93vRu96g3GgO3oKLsLGxoNyY74R8lZRtP1HNdMRxXK+Hfn1IE8bUY/0/rXVV6WEb5NTjr6SE60uaQUV1GIuaAeaKByRSAeajHWnscCox0q4ksR+lMpzmm5qiQoozRQBaOjI4yk86em7B/Piql3aGz8lhM0iyMV5A'
'~$b64_sahne += '9Mg8VsjGCo3gDpVDWEH2aNwfuSrnjHUEf1r5fCYyq6sYylod1SnHlbSKtjZTXkDTG42AOybRHnGD9amGkz5/4+YiOo/dnp+dO0PcUuIwThJtxAPqo4rTY7gcKx/HFPE42vTqyipdfIUKcXFOxkPpNwOVkgYdyVIqiha5aBI4kdpem44A4zXS4O3AwOf4q56z/dXlsCdgWZkPbjkY/lXThMZVqQm5PVK6IqU4pqw9tHuWU77S3bHXa4yf0rKudDtDMQY2gkPVG43f59q7JwqDLMwGeSKSXypY9pRHRu23Ofwrmjmc3/ESaLdBdDk49KsvPO6AQIQPmd2cZHT6dKpWnhOd1hlMilZV6AbsHuM9AeldBf2q2U0IjyEk3Arn5RgZ47iq8ZlRPtUaSxKC'
'~$b64_sahne += 'R5kfPQ45H+IrrVOFSmqlKVr9zO9naSLll4dsrXbguxXKsXPJz/Sor7RgsYKZkjB3AAcp7j2qW21eTjzgs6D+KM4P4jof0q/DqFtcuETJY9Vb5Tj6H+lcXLicNLmkrr70zT3JqyOfkjSVIE8iOPbkHyespPt7/wCeK27GxFpiSX/XHjAHCD0B/rWTY5W7tMcMsjqAfXDDFbcl1DbnfLJFG31yfp9a2x8nC1CktHr6ipJP3pFhFbAHH+FI+VON4PPcc1mS6wwIFvC7+rSnaP8AGqr31xL+7kuFUn+GMBf/AK9c9LLq091b1KlWijVu7u3s4Wmupo4okBZtxGce3PNeF65dfbtUurntLKzjtwTxXpWvQNPoeoyrGpWJDvdm5yMH6mvJppDuO7qK9HDY'
'~$b64_sahne += 'WNFu0rvqTzuXQiemL/rlpxJPSowSrhvQ5rqYE9FSsgOSKipAFGcUUhoAUjPIpAaUHsaRhg09xC000ZoNIY00yQdxT2phPY0AIgLJgdjU6YUYHXvUcHRwO4p6jFNCJF9au28kqkGORl9gapDkVYt32mmxHoPg26a4jmWUfPGACfUGt7T/AAzFfW8d55vztI+UcfJxkD9QD+dcz4JlQyTKThygx7gGuvtb+WyhEEMsIC55Zcnk59feorU6k6aVPci8VL3hsHg63Vladt3cqDncecfTtSt4Kj8pirsZRjAb7gPuepq1HrNyNx227Fv4gCP608a5dcBooGUdeWya4/YYlF81MbB4Rto0dWCklSilxznnBH5/pVn/AIRPTxEhWN4pAykuRlio7en9aY3i'
'~$b64_sahne += 'O6BG20jwO3mn/CpF8R4UFrNy3fEoP9KXscT2/IpSpksPhnTkkR3TzHGeSMZBPT9au/2XYKCRaxA7i5+XqzdeP6VnR+Jf+elnIOOquDUi+JYVIxa3AGeThT/WpdGv1TGpwM3XLeODVoVhRY0+z5woA/iPatXw8B/YcC/7cmR/wM1j6rdLf6ik0auI1i2ZYYJO7NXND1K2stNSCdnR0Z8jYTkFiR0+tdNWnN0Iq2pEZLnepvA4+9gnHy4PX/CkKphe4Bz6/wA6oDX9PfCpKRjkEoy/zGKU6xYA/NdwgfU8/XiuL2c10ZrzLuXGI4bKqB0yeKTeqNuC4PUkd6rPqdkDlryED18wU+K8tZPnjuoJADgsJAefzqeV9UO6JyQ4Lc4/nQC23nafTFRLPG5A'
'~$b64_sahne += 'SWFmx0DA59eKcX2twSWbt1waQzN8SnzNGkwePMjHHQ/MKz9EjzrMsmeUtsAeuW/+tWh4iy2mucgjzIwff5hVDQmxq1x/17r+HzV3U3/s8n/XQxl/ER0AOWx1YDqR1pAXOFzg/iQKRcMV+8V65HHNOIUMQuN5xkZ7Vw3NhTIBhQWZh1Gf89KazszEbyBgYw3Jpj7gdpBZm54yB+dNDP03KQOQKVwHtgyZYhsnuBn/AOvSGOJ0KPHE4bsyAj8vSmlgPlyBkcjHWgv82CuBj04x60XAQWNntwbe2HOeIhisTxHY2SQQyR2tuHknVWYRgZHP+FbbfKwA6euOtY/iGQFbONTndPnPphT/AI1th9aiRM3aLMtNPtJdQs4TaxlJJCHAXqNp9K2x4c0gjmwg'
'~$b64_sahne += 'z/wIf1rNtCf7ZsgCcYkPHf5a38k4HH1B6VvjnaokuxFFvlMw+GNFlYstpgHj5HYAfrULeFNKIKeUQxGciU5H4VsMcDlxgHjPQVGZOP4c+oHNcXOza7MY+EdMRQWM57DEnU/lTX8GWBx+8uEOOQGBH5kVtbi2G+YA+1LHjGcnavbrRzsLswT4Lsip23NwDjjO01GPBUOOL6XHvEP8a6NEjTJUfKeTn+dPOAA2eDx6U+d9w5mcu3gneV8u9+Ujq8f+BrIbRmSK4k85f3LsmNv3sHGa77eBgZyPpXJgbtOfeTmWQ7j35euzCRVS/N0MqlSStYiHg27fBW7tiD3+b/Cmv4OvwQElt3HruI/pXYbNr7Qo4HU08Bs/TqfUVy+0Zrzs4seDtSYAq1vz28w5'
'~$b64_sahne += '/lUI8L6p/wA8UP0kWu6IJO7kY6qTnio5CAMLjNHtGHOzhpPDWqJ1ti3+6ynFRt4e1MDmzf8ANf8AGu9JBIIIZejD0pHjI6HBz35yKPaMOdnnv9iag3/Llcf9+zTZNHvYceZaXC56ZjNei52R7hnC54qJv3Z3PKSoGcZ6j1o9ox85539jnQ7TFKDjOChzSBG7KT+FdhPJu1OYjdhI0XDHOO/9afpDMbZcAkszvlfTNdU4ctNT7kRrXk1Y40gjlgR9RikJHqK7y48wxksFdgeFOCR701Y8qpkSMv3IUYpYem6ra2HKty9DhOOxFABrt2srUsf9Ghz/ALgpr6daSDDWsBHX7gFdP1KXcn6wuxxRBow3tXZf2TYf8+kP/fNRnRNOY5+zD/vo/wCNT9Tn'
'~$b64_sahne += '3D6xHsZnhdD59w57IB+v/wBauiFQWllb2SsIIwgY5PJOfzqxXbRg4Q5Wc9SXNK4U1aWkHFakDu1A6ikJ4pVPNIAc8UynSGm1cSWMY5NJS0gpkhRS5FFAG0PmDAphcdD1NU9XXfpshVcBNpHthhVpkIUsWHTknkGoLuMmwuFXCgo2BiviqD5akX5o9KSumU9GJaa7i3BVIR/fPI/pWqJAwzjJ9OlYmktuvzgkB4M8ezD/ABra2qpIBJNdOYwtXl8iKL9xAHOWG0jb3z1rn7giK8kx8xjuR145yP8AGt3zcsduTgdQDmsHUyVuLsscEbXyOOw5/Stcs1qSj3Qq2yZ0TSbONw9KQjewIY7c8gDgGmMYiN6lCOoOevvShGBB4PruHb2rzTUztcwqW7jn'
'~$b64_sahne += 'E+CeuAVNP0R820gLn5JmA9uhxUevfPaBhgeVIhPy/wC1jr+NM0MbWvFDEfvQxH1X/wCtXor3sF6P+vzMtqhbudPt7klnXYwP+sQ7W/T+tUZ9LuE5Ux3KjkD7r/4H9K2FjC5C8Z7gcUIrDPzZ98YrCji6tLSL0KlTjLdHNExqoysiskmAozuD56cd+aswafdMDst0t0/vSHLH32j+pqC9Hk3txxuCXSPj6lT/AFropAIyflGM49K9PGY2pTjBwt7yMadNNu/Qz49Hi2gzzSSn0I2KfwH+NM1O2hhtojDCkSpMucDGQQR+NaO5ixxjrwTVDXItunO8ZAw6OffDD/GvOo4ipOtFzlfVG0oJRdjn/EWo/Y/Dl/CODcTCDOezKCT+Qx+NeUSSbs5OD612'
'~$b64_sahne += 'vjbUm86TSSq7Sout38W4fKAPbGa4Z8DgmvcUFGUn3ZjF3SI33/3sj2qPdzUoMa92P0p0aiRxuwik/U0yixCGaFGYEZHHHXBxUbjBzXT+JIoR4c8NX1vEY0a3MLcYBIOc++ck1zcy85HQ1nCfMrjsRZxSUGitBCdKf94Uw0Bu1ACEYNGaecNUZBFMBCaaRSk0meaQEsI2tx9KMbWINPgUkg4qfVrUWl2UQkoyq6k+hAP880ICAGr1hYS3TfKQPqazd2O9TQu0WJAzB+2D0qugjr9HJ0m5jmZwdh5Geo7ivT/D0dtd6RBcCOKRXMh3Mikt8x7mvCYY5ro/O7BRycmva/h+sY8JWMcO35N6kdedxPP5iuPGN+zS8y4LW5stpto/zS2lsxPX5AMU19H0'
'~$b64_sahne += '+RQDaQ47FVI/lVsnCnB3diSaVyARjBYe1eapzXU0sjmtStobPUEjgUJG0G7AJOTuI7mrelaTaXOmW88yTNLIuSVmYAnJ7Z4qHXf+QtGcYzb9+p+Y1o+Hz/xKLVflHyZIzg9TzXo1aklh4NPUwjFc7GPoNmpYrJcc/dQS/wBTmkOhWrABLi6Vs46g5/MVpt8q7iy8HC4HHtTRv5JHQZyTwT9K5FiKv8zNeSPY5u+tvsN8tssryK0W8lgMg7sdvaptO0yTULNLkXPllmYbPLz0Yjrn2pNZB/tWLd1+z/8As5rR0SP/AIlNuqjAIP5knJrvqV5xoRknqzGME5tFZ9BnBzHeRMPQxnP86bJot0Auye3Yk87gVx/OtZuAFJCjjPGeP6U/ZFsIXBz6cgVz'
'~$b64_sahne += 'LGVe5p7KHY5i7t5bK4jgnETGRS2Uzxj1yPem2lnPfeY0FvCURyhLNgkgD296ua8ym+swGJ/dyc/iKfoHy2tyShbdM2M9MAAfzrteImqCn1MeRc/KVTpN4r/8g+Mn+8sif/WpkmmXIGW05m9gykj9a6LcVGNoCj8sUHAXAB9selcv1+p5GnsYnMvC0MaGa2ljj3hVLcqG7d6cpYTMYVnMm0BjCDnHbOK0Ne+a1gH92dePz5qDRQTe3m0ZISPHH+9XVHEt0HUaRm6fv8pX+1XCtuMuoKVPfzP8KV9UnTBa+uo8/wB4EZ/MVvJI4bBYj8MUu9uAMlf97j8q5vrie8EaeyfcwRrEyDI1Anjq20/0p41S7iAZrtGUjjei/wA+K0NXIOk3qkD/AFL8Ee1Y'
'~$b64_sahne += '1lEst5YRsoZQGZgfQJXRSnTqQlNwWhElJNK5bXV7o/duIDxgfID/AFp51a5/gW25PcE/1q+bS0kXcbW3Zj38sfN+dMfT7JyN1nCdo6BAO3tXP9YofyF8ku5UGqXBXDwwsc8EEjH86r3k8l68RkijTy2LAqSeox3rS/syxw3+hovptJyf1rL1G1htLu1WBSgdXLDcSDjHr9a1w9ShKolGNmROM1HViRO0F0s6pv2qVxnHX/8AVV7+1cjLW756/KR/OqFtCt3qDQyO6qkO8BWxzuxV19KiZRsmuVPs4P55FViZUOe007ipqdtBy6tG2Q1rKPT7pz+tA1SPfzFPz32jA/WozpPXF1OOwyF6/lSLpTkZ+2Pj/rmK5/8AZH1Zf7wl/tK2j4Hm4BydsZ5p'
'~$b64_sahne += 'x1C2ZdwlK5HTYQR9eKy5Elt7wQNJ5iNH5gJTaRzjBp9lBc3sJnSSFEEjJhgc8GtHhsOoKfM7P+uwued7WNH+0rQnHngf7ykfzFC3tkrAm6hyTx83SqbWN6ASGtiB/vDNItpekEtFB+Eh/wAKj2WH6THzT7GjLd2+xj58W0KScsP8a5+ALHZWatjaXjBB9M5qzNHPBG8slvE0aAsWVwePypJHXEa+X5hc/KvHPGe9deHpU4Rk4yvcznJtq6OgWdXJQHnuOPzo3HoOc+1YBs5EO7+znGf7oXP6GmtD2azuBn1U/wCNcn1SHSov6+Zp7R/ym88hJyRg4xjFNKBm2tnPXPSsJ3CffW6XB28h+KSOVXfy0ublWHzbS7Z+vNNYJv4ZIPa90b+3DDJBGT90'
'~$b64_sahne += 'dOO9NQ7DtUucjd81Ywu2Vifts3ynnL5H409b9icrenPsV/woeAqd0L2yNtuvQ8dDmoA4lzvxhRgn/wCvWYt7IMAXan0yFNNWWXDDzo239RsA/lU/UKvkP20Rs7j7VetgDD7ePQKKs6ZO0WnQoiMTjG70J55/OqYt/wB3Ku7mQklsdzU6SzxRJGojIUAZOecV1YihOVOMIq9jOE0pNsv/ALwsGkAGDjBHWmMRmoBez4+aKMn2cgfyqP7VNn5oV6dn/wDrU8FRnT5udWHUmnsWqKqG7kHS3J/4GKX7b/07yn6Y/wAa7jIsmgCoBdAjJilX8Af60+OTzckBhg4+YYoGS0lFL3oAKQUE0CgAwKVe9IaVRTAa/JpD0pW601jgVa2IY0GkoopiCiiigDbx'
'~$b64_sahne += '0POOnPFJKispHHKlafHygJ5PNK3b8f518Hex6hzWlsEvbRjuB8t0wO5x0/St/OR94jPTsa5y14ubX2eT+TV0cChlDEAn1Nepmn8VPyX6mNH4RSdpA5J/vVgawF+1TBSx324JyPqK235mweQAce1ZWr83cee8B/8AQqjLHbEL5jrfCaVrIZLSBxENzRq20dAcVY+YvzkL2HFV9LJbTrXJJ/djr9KtkAnkA1wT0k0aLYztdG/Srgs5+QBgB3IYYqpo7H7XdIPulY2Jz9RV7UwDY3WQD+6f+RrP0b/j9mHb7Op/WvRoa4OovNfoZS+NGsPlYgBgc5zSsxDfdfBPLdqANw555HWmydGHbHT86801Of1YFLi9IOWASTPvj/61dCPnwduDjPPr9K57WAFu'
'~$b64_sahne += 'LvAA/cL0/GughJNvGxOSVGT+Fenjf4NJ+X+RlT+KQoPJHl4I/iHc1S1hWbTJxvDbV34K9gQatTgBt2BnPX8ag1ckabejJx5Rrho6VIvzRpLZnmnxA0+czpqUQzHFGsc3HRS3B/OuNkt3Z22kP7rzXspRZLfU1dVdTYnIYZHevGXA3twOCcV9K5XnJdv8jnh8KIzC6fw8+/alWL927FiXKkAD1PAoUDGcDNXNJAbVLFSAQZkyD3+YULUrY9E8R6F9q+HFpFFD++sYY512jsB84/Ik/hXl6TZQA9q+gbAA6fb8dV5r58nAE8gAwNx/nXHg5NucH0f5jl0Y8nNITUYoNdohxakJpppKLBckD4p4IcVDU0fQU7WFcYyU6CEu3tT6mtfv/jQ0A5QElVR2'
'~$b64_sahne += 'IJp2tMzXEfXHlqBTE5nJ966XyYpPC+qO8aM8flFGKglTuxkenFQ3YZx4ATry1TQnDhm59jVf+Kpk61e4ma+7NuCnJc4wKvx+MNY8ILb/AGG6Vomc+ZbSruR+nPqD2yKzNN/1yj2qDxHzDF/11P8A6DUTinoxo990TVU13R7PUhH5YuYxJ5bHO3PbPfmrqMF+XknOc1z/AIKUDwhpAAABtIzj610aABlxxwa8SorSaRstjnNa+bVIzuDZt+oP+0a1NEP/ABKrQgjOzGce5rM1oAaqnH/LD/2Y1o6Nzo1qDyNh/ma7q/8Au0P67mMfjZe2knBfgH8/rSKNucBQxznr+dKAAWAGB7fShCTLyf4f6Vwmxz2tcatHzn/R/X/bNaeh5bR7UZI3J647msvW'
'~$b64_sahne += 'uNagA4H2Y/8AoZrQ0I/8SiI+gGK763+7QMY/GzRjBQckKDnqKa2VJ+XJPXI4PtmpQM4zz9aRwACcdv61wGxz+vsv9p2q5+YROce2Rj+VTaBLiwb/AK7yfnmquuf8hmH/AK4N/wChVY8Of8gxv+viT+dejU/3WP8AXcwj/EZpscNnOGOSFzwTQXx8pc5yRx1AokJBbBxTf4h/u5rgNzN1rcsNsFPyNPyAOOFNM0dP391IDgfIpGOvBP8AWmasSXh5P+v/APZDUmjk77v/AH0/9BNd60wj9TD/AJeGoD/tAg9PUfWl+VF4Hf8AhHekc5AB5yvOacwAIwP4a865uZ2suv8AZV2WBJEZXIHrwKz9PUDVLNS3/LNx+grT1/8A5A1z9P6iqOmKDqsJIBxC'
'~$b64_sahne += '+P0r0sP/ALvNmE/jRtuqlhgr3GSKQDA3EsfTHU0qKPPxgUgA8+XgcLx7da882GhduQ2AM8YJzWNq2W1a3OcgQt/6FW633m/3BWDqfGrRAdBbdP8AgRrqwX8ZGdX4WGl4Op3DYJYRKB6ck/4VrMxGdvJAznFZWjf8hK7/AOucf8zWvJ1f2H9KWNf71hS+FDPnx95SOuadnaSWORikjH7wjttFMJ/efXFcaNDKv3B1VlUfLHAoBznOSTU+gyL/AGZHwWDtIzDH+0f04qve/wDITufaOMD9am0PjTrX3LZ/76NelX/3aBjD42aDSYXIB29eKiZSQJBgAdA3pUkpPmuO2DxR/Ah9v6V5tzYpaq4XTrrYMggL+fFVYeL+1GSFTcx98Lj+tT3/ADYMfUJn'
'~$b64_sahne += '8xUEfOoQj/pnJ/KvSw3+7z/roYT+NGoGwN7sSGbr6c03zCoCjOBnINNT/Vg9/wD61PXuOxNeebA2Wyh27FOSazJwo1OQKOEiQZx65Na0PJ59aypv+Qpc/wC5H/KuzAa1fkZVvhLOlg/YjgcySOee/NWNizBMpkAcg8E1BpH/AB5Wvvn/ANCNWU/1sg/2h/Oueu/3kvU0itEMMUZ+/DGxH+wDUbQWuws8UOQOflAH1qRiVd8HHA6U24A2PwPut/I1mm76MZi5b+zYlD4Zyq5z6mtSaztomQGAZY4GHI/rWXL/AMedr/vR/wBKuuS1opY5IfjPavTx8pKUUnYwopWZM1hEvBEq5PBEhppsYz0kmH0kNW+x+i0ytsBJyptyd9RVdGZ17EbaJGjmmLmR'
'~$b64_sahne += 'VG4gg569vSlJeS7SFX2LsLsRgn2qTU/9XD/12X+RqOH/AJCv/bD/ANmrtMib7HNk/wCkk/VBU0MbRLtd95znOMVLSHrTsMWkzS0hoABQKB0paAENKDgUhopgMPWkbpSnrTTWnQhic5ooooEFFFFID//Z'
'~$b64_logo_turuncu = ''
'~$b64_logo_turuncu += 'iVBORw0KGgoAAAANSUhEUgAAAbgAAABzCAYAAADqkhdwAACzuklEQVR4nOy9d4BcV3n+/3nPuXfqVnXJcpNtuTdsYxvc6MUYAkGGFEggoaRAQhJCEpKvRklIQkISElKBNCDEIHo1YLAdbAxuuEm2JVu21fv23Zm595z398c5d3a0VlkZA8kv+9qj3Z25/d45z3nf93mfV/hfbyqrWGvOYKGsZ4+u5TUO9OnZMiprwazjJlnPHv0kq7wgT8/G52zO5mzO5uyHasmP+wCeihXAs5a1rEXcWnDdn7+N7/b1Veb3l50scmKOEfXzjdoBS1JFfcmjieLFeOvV+imQMefzUSdur5p8+0Q2snuCvUOCTNK1baEb9NA1oMwB3pzN2ZzN2f9I+18DcN3AIogn'
'~$b64_logo_turuncu += 'As+b+UJtcXLq2Yk3z7bGnIea40WS5caZQZT+GmWDGkQNAB5F8SggIhgVBIMXj6NNrlleTuqj81m87w/l0a3ARq9ufctO3Ddq9jwsU7KdLtD7JGoD0K7yc2A3Z3M2Z3P2P8fkx30AR7LVqDkT5FqkAyq/x8PHVIy9vCSlF4FcosjJqVYTAMXjxaF4QL0oXkFVPKoB3rQTwhSMCIKgGEDFq7dGrBgVjJQwpIhAWyZwmu3ykt/n1H8rY+JbG/Nv3b+W35wqjuuTqA2enfgf6UWaszmbszmbsyfZ/1iAW8Un7Rms6oDFO/jOvHnmmBeAvBr0ijLVRZYSOW0cbWdQpwGqRFEjCCBo+BsA0fAXCCiohPcQQeOaoqiioHgVQUCNGAxiRE1iKeERWoxnHveQ'
'~$b64_logo_turuncu += 'k/aNmjS/8tjAfbd8bNfrJyCAMsAc0M3ZnM3ZnP347H8YwKl8Esy10An3/R7rn1GV2s9aY1+ZUD5BsGQ6BdCOwCUGMSbAVfTOOpAWN0vnL48WubSuZYMXFxYsLkmAOYMKIuqDjxfCo2pUwEKSWCnTZoJcWutzml+dlJ2f+Mv8BXfELci1rDVrufaAHOGczdmczdmc/fDtfwzAreKTthsI/shueCFqfxnkhRX6qiptFN/2eECMgqgqAmJCeDG4ZJH3oQH7EAFViScqUHhx4vE67WCJCKLB6wvrKXH7AQqD56fT3qBgJPFGEq+KEZLUYGiakXbG5BfbTHzgT/Nn3hy3zio+YeeAbs7mbM7m7EdnP3aAW42ago24ik+WzjbPeFVC+mbgOSEE2coBJ2AM'
'~$b64_logo_turuncu += 'RvwBxyx0RRnD3wpEEklnic4qguAjWHV7cYAqBlNgYPT2Ckdy2tdTVRRRixEjCYKNUGq84hTFWsq2bca8k/YNU2bfP/5p+9lfBFwIXTZYw5q50OWczdmczdkP2X6MAFeEIwN5pGEeek1C+TdTqVxkMOQ6lXvUK9gAXEInihhDiYKKEYOqxABlALjC64rLHJB3Q7Tw9/B4HHlxOCSUsZJgSUkoRVDzwZMTInFFMCQUewlB0RxHjqeN0wyHcx5vSlK3DkfLjn5nSLa892/aL/kCBDJKN2lmzuZszuZszp5++7EA3CrUro0D/B/y8LkqyZ+VpPJiELxkbRuOy3g0gBfRE9MIMjGcKCGyCEgMJ0r4rLN89LsKmok6VMGIIZEESwmjFhXIaJPJOG3fZJIJ'
'~$b64_logo_turuncu += 'xmUPuTSZZD9NHceLQzpXzFChQp8OUJI+SlKlRIWy1qhoL4mmiCZk+DwjF0sldabFpOxfu8ts+P0Pt39qw2rUNEJOb660YM7mbM7m7IdgP1KAU1QaIGsQv5rvD4j0/K6Q/HJJqj1OW20VFQNmGqYKUoigmCKxBmiH3E8nxyZ0ByIJwUu8ejw5VgwlDUAkYpjQEfbwBDvlIbZyH3t0I/t5lEkZoilTqG1jjQl+mlcEiyENeT71CJCQklDFkmA1pcoAgxzHPFnBcn8eSzhV+3URVsreqUeopBN2z74xu+Xd72s995/hybnHOZuzOZuzOXt67EcGcN0D+Wrz0LVG09Wp1M5w2s4RdV59IoCJ2TQjEVy0O+UWeI1SOGedICLYDsQJIj5m4RJSqiS+RC7j'
'~$b64_logo_turuncu += '7JIH2Sx38ajczjbuZyTZRibjODzegzgwGIzYEKo0KSVKoUhcRa2WEGwnTCpisKQiXlCChydiEcokUtGK9jOgy1nMyRyjp7NQTsl7dHGqYIbN5k89mn7z166betf2GLL0PF0aY3M2Z3M2Z3P2owG4Iuf0O3x7sEeW/7VI8nNOPaBNI1jVwLs3MewYDkwK5kgsWAON7I8iBFkE95TiswBrJSqUqdMm4wnu4SH7FTZwEzu4n7ZvgYHEGiq2hiUFBK8epznOOQqcERE1YtRiQQ1GEyypoEaNBHizPhUrVsGoxaqhpJYUSyKKk5y25NLCaplBlnOCXuhP0mf5JZxdzmR00x674Vf/sn31VzVQQJkLWc7ZnM3ZnD099kMFuCCvtdZcy7VuDQ9fnpjy3yda'
'~$b64_logo_turuncu += 'PrstzZZXbwwmumOBlm9URAouCCZ4aTJ9oMp0eNCK6QCfU4fHUdIeylJmv2zhfm7gHj7LjuQuWukYFoPNy+AFjRUFxgQlkwI1VRVVH3N9wRc0iBixiIaXFatC4gzWG7ViSRNRG0sVghdp1GIkARUMJrMYLxhRxGBEatrHQj05P40ryws52bf85F/9sV78bqC9mtVmjmU5Z3M2Z3P2g9sPDeAC/T8oeawxG381ofTnVm01o90CksIPC3JZobBNRTDa8Z+iwgixPq3wqsKvRiTIcqlSlj7QhC16F3ebj3OvfJlhsxVjoGr7sKSR4u9APLnLO8QVETNdZ1CU0SHqUZNqujvV6pcSKX/faLotMXafdeVRET8FIEpJ1PRl6ueJml7F9YixC1C7wsBKQ3KS'
'~$b64_logo_turuncu += 'iDnGYBCElCqpljNLqo7cZGbK9/mlcra+JJ1n5n3h/MHzf+baPYvH50BuzuZszubsB7cfCsAV4PZObunts0vfl2r1zV6zHFHvUdthRQZ/B6MhMtdhShZAE0OURQiyEEcGxYunSi+GEpv89/lv+QcesJ+lbadISUm01DlDMQZjBBFhfHwSJTvgElTKFSQSSjoyXigGMyWabDVq9othyGK2CckmHJsTLT9K2Ty2a2LT7kNcBXNu9dtL221/mhd/CcKFVtMLrKbHJlIK56HSbplx2tr0x3NhZVl60tdPWHDKT63Z+uL9cyA3Z3M2Z3P2g9nTDnBFvu1d3Hlcrxm8rkLvpS2dbCFqQyAymFcwCDa6TkEXMoJaoQ9ZhCgj0UQMeM0p+RpVqfGY3Mk3+QAP'
'~$b64_logo_turuncu += '2C+T2SkqUsX4FKd5rF+LCiUmrJ8mKRdedBH1eoXc5Rhr2fTIJh7ZuJE0LRFq6kBFI2NTRAQTwqU+gLFYJJYuGMw+o+lGo+YOJfnvsklu39F8bPOhuCLn8eKFmfUXi5ifFOVllmQBalDIcmm3awzULdziyqOr7pj8yk5YbZgDuTmbszmbs6dkTyvAFeD2bjYdXzXmSymlsxztKVUtFd4Y0NF+NHT8tuKDWOOmXYUAiqjEOjRDlX526EZulr/jLvsJMjtBVeoYEjwuhCJ9wATVac8vc216e3q5+847WXHySdJsTlGpVPUDH/g73v72t9FT68P7gsioOu1l4qZpmxKZICIgRpAkAJ6JWiyyQ8R+z2rpKzXK39zc2rgpnpmBCyzc1XEdz+EFJ2pif8J4'
'~$b64_logo_turuncu += 'eY2R5OKUCk7ztiAlxH9Palx9x9jn9oV1mQO5OZuzOZuzozTzdG2oALc/TB89u2rs9Yb0rEyaTS++pJ16tGl9EYOIdnJr00QPioLtgE4YFbzkVOihJCVu5B/5e/MSvlv6V2wCNelHFXKf4b2L4FZsr9Ci9Kj3OOeYmJrEe493BQiGn2IKoeaIbtqRbLaiakSwIIlComBj+Xju1LWdupbHt71xS73kP+FM64PjTHxvYfm4Ty4unXzNGZyRFOB2BmeUruTK5D6+8dj9+fV/nfjdlwv+xZ72WiOSh3ydvTif8h+9YOnLaqtZDf8DJNXmbM7mbM7+t9nT0vB0NTcm1yL5HyTrLjYu+ZzFLslptxRSNKKo0PHapgu2gxUqJIHQOK1KorHMu5eFbONuPsPv'
'~$b64_logo_turuncu += '8rD9NlVboU5/AE3JO9suauNUOzR/MAb1HiMm1tYJ3vuDBxGDlLKIzKDqi4iqJ3BmIiiriAb/06I+1H8ruaBe1WPEz1d1q4xxq3aX299bIietTaTnuvVT924DuJIrE4CbuTnD8TXga+elV5+b+uQNivnZCtWXNPdMvn8Na968ilV2LWvnisHnbM7mbM6Own5gD24VatfwnPz3eOCZJV//giBLHFlLCBXRsbdaoNtDgBgBlWnR4+lSgGktkpwcQ5mEEt/Qv+Vv5Ro2Jt+mbnoRTXDkqPguBZMQigzE/kj7jzBmxGBtik0s1lqMiGpEQe+7on8y89diywH4QnMBFT3gyItWBYqqiqJWRa3inYq2PXnmJb/YSfa+th+5bVll5f87rnba0pu5Ob+Zm3NY'
'~$b64_logo_turuncu += 'ZVexysJqc0/25XvvcJ//9dy0n5fTvKFM+U3nl172jrWsdatZ/bR523M2Z3M2Z/8X7AcaNFejZi3ifp/7Ty9J9TNgFnlcS1Vtri6w7zUO/xo8LI/EjmwmZLQ0FHgXSiRGBU9OLwM4Jvh3eROfT34Hnzap0ofv6gaAFrVrxKDndNFcYIeYDhszieCWJBZjLXKIoF8MVYoKwZETEY0gVuT0wjY1enQeL148Ral2gEOPFxVnQY2gbU/WVMmWO9pr2i7/7rLKqb+1nEuqsNatZS2wBlhtVrHK3pN9+d478s+/KGfyV4y6tzyj9vwXrWGNnwO5OZuzOZuz2dtTHjCLUoD3sGFh2fSsTaV0jCdvOXWJw0kgh6gUyv6qikfwqvjYYKYojI45OUTBkdGj89is'
'~$b64_logo_turuncu += 'd/ABeSkPJF+gZnpBLR4XC7J93Kbv5NCI4U2JLyOmSMMBYZ+qiusioEyvGLZpjOm8wlqdJjyE3XSa60QqSlcjHQn9CbRQ3JIQYA0vZ1R94vG506ylkh2rkv+Fq+y97ZjSKS8FHOBhjYRQ5GoD+Dvzr/yDNflLEF0Aq+wa1sypnMzZnM3ZnM3SnmIOLvgqq7kxcSb9tzK1MzMmmqim0b3B6DR8dcoAirU1dAkwUVLZIJGA4qnpfL7Nv/G59Hdwdoqa9uBwocVNwUnRbpiJRBGxWBFskqCqtNttmq1JAKxNMMaSOxca8EAnT9eBLBEmJiZCQXaaUi6VsDas451DOrnBaQWxrhPqqKp4VWyne4GP9McQMzWAEaxXl4M6I/Zcb80Xl1ZO+adEzHu2TD28'
'~$b64_logo_turuncu += 'HbBFacAqVtm1rbWP0eKxp3af5mzO5mzO/u/aU/DgQh+3NYi3cuw/lKhc3dTxlsOlnQIADfViM8l/ncY3kewR3jNRLlmp0cdX5c9Zm74dYx1levHiC1oHRfubDk9FBDEWmySgnomJCUZGh5icmKSntybnnXceP/uzPyuLFi2UPM9IjMUmFgAbvbTip3rPy19+DS+9+qUcd9yxZC5neHSI8YlRcpdhjMHaIgwai/boClvS1QG8eC96dT6en8eLw4kXZzw+ceraXp1T3C+3ffa9pZVTf5rgzQGYSCyRp3af5mzO5mzO/m/bUXtwRZPSNWbj75Wk501tnWypuKSQSRZi3ovgmWmX51PQSAKrsiBweMCQqOU6805uKX2QmvSiXvGSU2xXo8RJASbGBLCZ'
'~$b64_logo_turuncu += 'nJoElDQpybnnncOVV17FVVdewRlnnsGyZcukp6eH8847jx07doi1IQ8HqAk/SZIEQ0o7c7z5zb/I1Ve/jN27d/Pwhg18+9u38PWvf5277ryT8fExQOjp6cOIBG8wljJEII/BUAKwhY9UUEQNTjwmFq27EGYVwZrQPNW3jJjl4P5zeWXlM09qLv2tQEDp1MDNhSbnbM7mbM6O0o4K4FbFWrc/4MEXWcprcm21UTUFTT8QR0wMPXb1uYl6j50+bQRKoqIIKamU+bi8jTtKH6MufZ3OAEXpgMZwp8asmCpMNUP4ceXKU3nZ1Vfzsmuu4aKLLqSnp6ez21arxdjYWAcdnHdFaLJTCtBhXKpnaGgI5xzzBudx+WWXcflll/Hb7/wt1q9/kK989St84rrr'
'~$b64_logo_turuncu += 'uOeeezHG0tvbi3c+dh+YDnl2yhSmhVDQTsVfRH71qBh8JOIYsYmqZopTNcmvPVrZfeLJtWe+7pH9t48yV+g9Z3M2Z3P2lGzWABe0EcW9m43HJmI/hKrx4ryKGtHA5jBRHjliSAxJHki5DzJX0gGwChU+Lm/njuRj9Eg/Th2BjjKtJwJEjw3GJ8YAuOyyy/ilX/olXvrSlzIwMACg7VaLsbFxEYFyudx51ao1AJxz5Fle/B7ZnUGE2TlHvVbHWqu5z2k1m2RZhhHhjDNO45xzzuZtb3sbX/va9fzDP/wTN914E94r9Vq9Q3SZBrnuPF1UkQ4LxFSdaCcHKDGEKUmUBMubRtKXZ1OTXz6xftarH5t4YBdgmQ5dztnTbArC6qMopm+EwMQP8ZDmbM7m'
'~$b64_logo_turuncu += '7Gmw2QKcnMmZsopP2kT0n1Mqx+Yy1UI1KViLItIZy6Vw3uLv04RF6ZAvUENVevmEvIPvJh+hbvoiS1KLCF+H9p+WSrTbLZrNSZ75zIv57Xf+Fi+75hrK5TIAk5OT5HlOkiT09vZ03tv02GNseHgDw0MjpEkQX87zgBPOx58uFG9XymVuvPEmli5bxgknnMCSJUsoVyq0my0mJyZJ0oRqucKrXvkqrrn6ZXz5K1/hz//8fdx2262UkgqlcgXn806eUAvvM5x2lBALcO3Vh6slsVe5GBx5KJnApF5dS0QuU2++ekr13Gs2Tt27DVZZ5oq9n3bT1RhZg2fNUQDWmh/iAc3ZnM3Z02azmrUWMlx/YB769Rr9f91msgNusQuaFCzDkHkr6s+mlR2LT4TQ'
'~$b64_logo_turuncu += 'XLSXRXxB/oAb0vdRk56gWVJQKbQDEVhrGZ+Y4Pjjj+Nd73onb3jjG6mUy0xNTpI7RyktUa4EoBsZGeZb37qRG274Jt/73vd49NFHGR+dkN56HUWxqeW///vbnHHaqYyOj9HX38/73/9+3vkbv6WLFi5kaHgYRFi6dAnnnH8eL3zBC3jec5/DypNPAWvJ2m28hvxfmqa0Wi0+/OF/4Y//6D3s3LWdarWnu/6gA9DF9Zj2YuO/IlgsiMFGYo4lxWiCUZMnpGVEHkhL+hOPjK57lP/d4cojPWs/co8oypTqfT/dP3hiz+RyKCGiJmtltlgmI0U184kt5WkiuUrbeVfNBz88Msds/T9m2hiQhg4dlWxeYw0618T4x2dH9OBWo+ZaxP0+684saXlNLlPO'
'~$b64_logo_turuncu += '4K0i2MJN6VIg6YxTUjAJC68tMOk9OT0yn2/x19yQvo+q1PHRtfFeKTqeWmvIXc7UxASvvfan+Iu//HOWL1+Oc45mswUi9Pb2ArDugfv59Gc+y6c//Snuu+/+zrFXShXqtWoIEHpIrcVaA9YcwJ5Eg0BzrVold44tW7aw6fHH+NxnP8uihQu5+qUv5c1vfSuXXHIJQCxBaGFE+JVf+WVe8tIX8/a3vZ0vf/nLVCt1jLVocS5MMz+jFBhK6IEXyTOheYFRvHpRMjXGY7xNxNNKpHSWz83Xzuw5/5p1499/kP+9IHeYL/m0tztTxu2HdjCrMSL4vW/oOaMvGfuUeF2BOodiU1E7PSTlQZvA5zltaWGk1iL/S5Df19UavL85Y/Vq/ZExfRvxNZvPG2tQ'
'~$b64_logo_turuncu += 'GoNIY/gHfrDCNo4OrOac/R+vHXE2oqgR0IY8+vmK9FzTZiwzKrYglmjgShYFAJ3Nmshs7xRDq+DEUddB7uZz/FfpjVRsFfVRczKKMRdeW7PZpFIp8573vId3vOPXgQAsAKVSCDfedPNN/MPf/z1fu/7rjI6NUk5KlMrhs9CY+0D2Zr1e4+Zbvs3KU1cyNTlJtVbjL/78z3nXu97FgoFBsizDq0YACmvmeU6r1aK/t4+XXnM1v/L2X+Xiiy/Be8/E+AQiUKvVUJT3/PGf8Ed/9MeUK1XSJCXPc9T7QuorgF5R1h6L0YVYlI6E2sD4ucFgtaSJpnkqpbIV82CatC9/aOyh/fG+/a8YWFXV3HTTTebxm25K7hsdlb6JCWHpUtixg9F6Xdm6lXzJmN+5'
'~$b64_logo_turuncu += 'c7MObqrq89/1Lr9q1SoVkR/a+RU5t5seP750id16UyV1F7uMDLCR/drVi1ALXpBPErFttRunxpZc2r926xBEgu+c/Y83bQzYhg7pmjVP/bnSxkAdWBb/DF/aaZOul4kvC0zSGHp4zov78dhhPbhVqBXE/T4bXm2pXtNiPBPFFqx4hdgNO85rZHoCXkBeWNKgOKrU2MnDfD75bSklJYxP1JtY6uUFnMckhqmpCU44/gQ+8pGPcvkVlzE1ORXkttKEJEl46KGH+NM/+TM+9alPMTU1Sb1WZ6BvIKikuLxLZqSjM4J3nsyVijIBijIBEz1M7xyojz3pivMSyqUStWoN7z0f//h/8bnPf5HXvPZa3vnb72TlypVMTEzQbLWwxvD/Vv8/Oeucs3nzm9+q'
'~$b64_logo_turuncu += 'kxNTpElCO+9urlpUCk6HbkWK6UHYn49zRAGcZiJGE6PSSqieLr7+odXw6jWsEljb5S7/zzNVNR/84Actaware1e+/4SVz7tqxdnlWl3Ei6qx4FKwYox6RHLjpeVda2TP9t1bfuXaax+/885/bl144VuyI+/pKdgqjKzBNd+8481lcRfnLVoEtThfRJUlJERVRPBeRQwOK0mLyvsH1m7dr6uwsnaO+ANw5wWaXnDN4FlAiTCoQxjgD/Z8FqDgmS6B6Q4BdeQTun6ag3xefNYVIjlgGQ+MAUPALmkMZyCsXq3maMOG2hiw0hh2wLuA3wKmgPQQ51UAnAeqwH8K8vqubczZj9AOA3AqZ4C+g+9UjcgfqHjtIvmHJSLLseiF7eNjJrFeLVDwA+oZSchp'
'~$b64_logo_turuncu += 's9a8jUmzm5rvR8V1CCoqgrGWyclxzj7rHD79qU9xyqmnMDY+jhGhXqvTarV431+8j/e97/3s27+PeYMD1KpV2llGlueABs/rgDBXRAs8qGd4dJjhkRFazSb1nh7aWRsLmAJmZLqrAQjqPZlv4xRq9R5y7/jwv3yYL3zxC/zRH/4xb37Lm8jzHO89rXabV73ylSxdspRXvfLV7Nmzm7SU4pwLEmBdHcpNVDvxopgO2zSWWoinmUPNhsI5EU08riVUXvn53ov+lLG17/qfTDq5884708Zv/EbvlS9+8Sl7rln/uhf39Lw4SZJlNkkSIq6reouqiIiKMR7wqtp25+R7zr7ggs/f9KUvffhrH/nI4y96/esnns5j09UY1uAn3lI9Js1bv4vgxBSpZDq5'
'~$b64_logo_turuncu += 'Yx/LOuOj4I2h3NT04XbljP9UvV2Q/x0e9A/TVq9Ws2aN+AuuGVwJfBOoMe3ZdMfnu0GoG6CKazjTEypMZ7wvM5aZCW4zrQWMA1u1MXAr8AlpyHfWdB37LE/Va2MgAV5CAK0Shwbw4j0fl/neLPcxZz8EO2TcfBVrzRrE95r5v1iW2jmePAO1BlM4R11P7PTzHDpfUySYEFW8OBIt8VlW87jcTqo9ZD6EA0UEayzVapXJyXEuveRSvvrVL3P8iuMZGRlBvader3PPPffyvOc/n9/9vd9lYmKcgf4+8jwLYUv1weOKnpsRwQqk1lCKr0pawrVavOZVr+Lyiy/mpc99Ls+/9BI++k//yOJ6jUQ9iQErwatLRLSYimrcrnMOAXrrfQztH+Ytb30zb/7F'
'~$b64_logo_turuncu += 't9JsNSmVShgR2u02l156CZ/5zFrmzx+k2ZyMHQxMB+SMEF1exasLbX/iq+0dPeU25y+ZYiSD1FissRjRxPms7X3pty/qv+SVAdxW2YPcuh+rPfDAA6Vvf/sbx6z6hTf9/KWXXfaJhUuX/kpPb+9JlWq1bNPUpDa1pcSaNEk1TSsuSVIfC/BNkiTVcrl84tLjj//1q15xzbu37Hh8+YavfKUcN31Uyf1D2vow5aq49nuM+CUux0G8JSHu3jEPOA1etzfGZ6X67y74wO2jNKZThv+XrSGDxdW6HBiMv8/0wAqPxnIg+El8r3i/WEa6ljNdr4N5bt37OxgAVoDFwAXA24H/1sbAf2hj4Jg1a8RrY+CIecPVq9XE/N1K4AxCuY7S0Y990kuZBrdJ4Nsz'
'~$b64_logo_turuncu += 'rsec/QjtoDdYUfkkq/xv8cCShNJvq+Sh0i3WsCkGVYmhx/C7w2M0pao1DD7mmAQVRy+D3Gu+zO3y74TO1ZmqelVVvCpJkjI0NMJVV13FF7/4BZYuXcLU5CRGoK+vj09/+jM897nP4dZbbqFe60FMyMflzgXxZFWMEWxH21KxRkgNlK2hYgzVxFC2huGdO9n+2KNse3QjOx7ZSGt4iGpqKRkoGaFkIZVOcYN2N68rBkHvPZVyhcH++XzoXz7ES170Up544gnSNFXvnY6NjnLpJZfy6U99mvnz56PeUyqXMSbBWBN7xyneO7z3OB9AzqknMY5tY8KJ/RlvPGOcoZYhtYkYjCDOOO985tK/u3zw8mNhrT/UPfxxmKqWbv3mN499/vOufuupp57yF5Va'
'~$b64_logo_turuncu += '7fg8y7M8y51zTtV5cerEqRaX0sRLLN57Ue9VVdvOuWzB4iU/efazL3/Ojeu/1xu2/TQcXwwrTr6p8jrB/ZzLaanEkJpAMWULWecYqgaXpKQ5ycf6/n7/Z3UVdo5YEq0xVFyH53Mg4BzqdSg7GDgdbjuH2/ZMIMzjqx3fez1wszYGzpDGsD8SOaYLxC8jeKiFfN7hXkoA67uAdYqKNIbnnpkfgx305q4FI4j2mtovlrVnuVeXWTGhELnw16Qg/Qs5jgr9TKUT3Jt+g9RUEEkQMVS1j0ndzVftGpLUxMaj4Zlx3oEqI6PDXHzxRXz2s59l/oIF5M6TJim9ff383d/9Hddeu4rR0VHqtZ4IaLH0wAfiho+jnxGw0UNKghdGAhHohEpiqFfK9FQr1Kpl'
'~$b64_logo_turuncu += 'KtUSaWqxoqQCFRHKRigZSGJ8SopJfdGUNZIOvCrtPGPewCC33norz3vO87j7rruoVKqo94yNjXDZFZdx3XWfoFqtYU2QCQsqJ8Fb0zjpK7otRE4l9ZLlkw/18NOntnnb+fvY2XRIYFkar855J8sm2u6vQqJo9Y/gMTm8qaqoqnzsYx+cv+KMU1940kkn/5qIkdzluRjstIDnNEoF4pFDQUznMosgYlElTUulvoH5Z08NTw6qqjHmB0vS62oMa/FDb+k/IdXsT70PA1VnRCoCAAUxKejJqRi1uZq9U9XB1QrCGXMzcQiTYEFUGwMDBA+p8MgOZ0cLWocCstkCXbcHmMT3WsBJwL9pY6DaWINqY+DQ4KtDxf1+zhHO54C14s+bpTHsaAz+j5mE/l+z'
'~$b64_logo_turuncu += 'g1x4lWvB/w73DQJvzGTKB56fjQLKSqe9DaELQI1BHrN38o/6CiZlD4nWCShkKdHD9fb9jJe3UjE9BLkToRBYbrebLFywgI997KMMDAyQZRkg1Op1/ub9f8vb3vY2SqUylXIV76GQ7Oqk1jgwEG8FEmNCZwEjJEZIJbQWL6GU8FRQyqIY7xHvsaqkEdhKEsDNSvAEjYARr0VosdBn8V7BK61Wi76+PjY99hhXv+wa7rn7+/QNDFAql2k2mzz/+c/jfX/5F4yMjnTW67T4mfm90CBEXUoMpFX+/M5B/uQ5o7zxlO1sm2rjaeF8ZnPfypw3r35W38WvgjV+1Y8xVBkIh6I33XRTPRtzJz/j3Ge8vVqrVlS9MzYxodUtB6T0BeiUjxDiOVakiHVTdHUv'
'~$b64_logo_turuncu += 'l6vH1nr65wOiP6gLtz7IDtTc5F8m4o5RJYM41+qC344CjRGweFsSmyW19w7+za7HIzllbiYOdCm/nAscy7RnczR2JM/uUOvMZpuHWi4leHPPBF4WySYHj2Q1BkRCKLMHeEZ8uzvMeqjjKry4ufzbj9medGM/GSBISySvTqmc6MlzRY3GljCWBEMAOoOlj0FuNx/lw+5VNN1ezsxfzITuI2OSVCo8YL/KPeVPULfzEENHJLkY3XKX8zfv/2tWrDiRdruNqlIqpXz84x/nt37znfT3DpLYEkXj7SK2VXg9RXlC8CqLHJrHiGJRjGj04KBmoS8V+lKhN7VUE6EsnrIoFVFKoiQoCV4SkDT+HcAtDNFhvyAo3vtOa55arc6unTv5iZ94JRs3bqRcqWCM'
'~$b64_logo_turuncu += 'odVq8wu/8EZe9/qfYWRkH9478tzFOjkQDMbY6esCOK/0lx037ylx/fp+/voFTV66fAdbmi1ymST3LfHeaTsv/cmqFRf0rw2hyqMdKJ4WC9FWTW766k0DVz7vBT81b+HC0/I8z0UweD89CYn4VRCQIIJa/AzbKTIJqTARypXycinZhetuuqkKB8xpjsqK0OTULw2+oSTuVbmjiWKVQIyKHZQ6uqRiITG4JKGUU/pudcGr/q7wAJ/yhfr/m0nHK7mEw0vJzcbb+lFbAUAvPNxCXUXdK4ETmc6tHc6UAKJ7gXu73puzH4M96WatAn8lNybG2DeiimihPhJm4VYSBKFEjZIkfM78Dp8276BtJjjTvJh+BmnKBA7PENv4kqzGmXanD5u1YTBPkoQsa/Om'
'~$b64_logo_turuncu += 'X3wT1772NUxOjJHnOaVSiZtv/m/e+pZfpbenBzEmMjKLeFInmFXEDjvdCqYz04FkYmMeMBEoG6gnAeAGU6UyOUppfJweo/RYoWKUVLTjuVnxJBLEVWK0qgNtRflBJ+gmBu89vT19bNm2jdf9zOsZGR7Bxs7hrVaL9773zzjxhBNptaYQUzgqBmO7pM4KgFNHnrdo0+S9dyrNoTYffNYoVy4eZnfusOIMqlniq6eOjMx/E6CrWPVjCYOICO9///t7XvKKF1547InH/7T33ktEiqDz6TsLKiom9kqPLd7FioggOBeDXmHyI6pKuVpd0DM4MH9oYnugZD8FL05BzFrc8O9cuMLkE3/mnM9Vwy0t7mG8pfE4I4NA1Xgky3rmvVPW/Eez66M5Axrayb89'
'~$b64_logo_turuncu += '6zCL/ThB7HBWjB6na2PAcoia0q782wUE0Mpnse0imPQgOrRNp7tYztmPwQ4YFFfxSSuIXmYXXmG1elEurVxRG0vCCHVajhq9iOR83PwqN6f/SNn0IWI5Q54TwnrqqFPnu/wHW7gXk5fIfYYSZK7K5QrtLOPUU0/jT97zHibGx8kyTykxPLLxEX72Z19PlrUxVkJdG2HfBY9blJjLi2BGAF/RUHYuMcyYGKVsIBVF1GNRqsbTXzL89l/8Fb/z5+9lfgI9xlGKsmNWQo84W4BODKiamCBCVaMISgdkw6UJ3crnDQ7yvTvu4O2/9g6stWTtFq2pKRYtXMRf/MX7MNaQWBva9JgC1IrO5EF42auj7dqU/ATf3j3J1x4V+oEPXzLC6fPaNLWiNZOKqPWu'
'~$b64_logo_turuncu += 'XXr760573vwflxd3/fXX15cuWLDirHPOeWeapv1RRdoEp0ywYoKQW0QQV+QyVXHxaE3M4anv5CLFe+8rlcr8vt7BpUP78t6nfICrERVLeXTze0qmvcgrbSlmSEYKxpsiaOjbLopqZkuS5Lb2j7X37rxljlhyoCkqkYW4iDD4HyrM1812/J9oA0BFGsMHzcM1pvNvl3e9faTzKT6/VdaIpzFong4VlTl7anbAQ3kGqxTA+vQNJalYg/EhjONRDT8rWmNS9vAfvImHk2/QyxJyMgblRFboJTgy6sxjgu3cpv+G8ZZmPhWEiAnxp8QaEmv48/e+lwWLFtJut0mMkjnlF3/xTWzd+gSVcomsnUW5r+nc17T7BqJFXiyMVdIhmASgSoFUIIn5t7IBmlOc'
'~$b64_logo_turuncu += 'cPIZvOyt7+An3vbbnLryNJJ2kzTm6qyG0KYVYldyKGAojIkR9qbTRfFwwuA8NdWkt6eHj3zk3/jQBz9EvacXRRkdGeEnX/0qVq16Dc2pNuVSGYnim8UUz0voaq7qcOpwPsN5x78+DlM5HNMH//n83SypW7wfMBaT4yrHDu+uvIUfgxenD2hp/T33LH/2lVe+rd7T8yzvfWatmBi3FOdVor50mDx0KjkCtSREBuJdjd0iwqUMqF8qlWr13r4VPp/s+eQn1RYtjmZrn4zANPrO5a+qmNHXOqfeGGrGaskmmqappklCmiRhzmEkRKVtIpVMy4+3Fp/3x4oaPjkHbgfYNGniWcAxBM/maCZXxcRiJtXeHeJ1MDr+09Ensc0hQqtdID4IPDu+faTvVxFI'
'~$b64_logo_turuncu += '8sC3fsBjm7OnwTo3TFFZg/jf4OZjDekL2zQ7s7JQyO0kpcKo3cm/yC/wRHorJcLgjVGO989gvj8e1NLHQv5bPsK42UMiZcCHfJV3WCOMjIzyspddw8tf8XJarRaJtdT7Bnj/+/+Gm//7Juq1HtrtdtCoDFXB009yBDsrgjGRIiVBhsLEIoaE6MEJWPGUjFBPhYGSUMk8V77iJwFw3nPuJc+mx0FPCmUTyCdJ8NgicNIBURv/llgM3hUlBUL5gPeePM+w1vLu3383Gx7eQLVWx9pQU//ud/8u8+bNQ6NoMx26jQ+yXupxPhQaejVYC7fsduzIhDxJOWUZ/OEVT5ApJJoa5702W+aNb77ggv6uDuA/VAvOssrff+Uv5l1+5XNesmTJktd47zMTTijA'
'~$b64_logo_turuncu += '/wytTwAn03ku0zVWOIh1jKE6o8ivpmmJ3sHBJeNTY6VVq44OZBRk1Vr8ng+/sVeaU6/wXja4Uu0RV60/4qr1jXmlujErVx/JKrVH8lL1EZdWHsls+oizyUPOlDfmSc+7+t59yx5WH8CHOZTNJq90uFzUD/QqWKyqeqRln257bvx5pHujXa8i0pAQ5qBJ1ys9xCs5xOuQ4cVZHA/AfqAVafwH3uNpEs35wAnMDsQ1HtdW4G6gu5Rizn4M1lEyWRuwwtXMvBeVtbIop9X2qA2ei5cyVVp2mOvk19kj95NqlaZOktgSgrCMUwFDqj3ssA9zh72OsqmAD5R6jbzsVrtFWk757d/57c5B1Ht7WbduHX/6Z39GkiQd5Y/OYCfT/hsEgoeqYGIuy4pgURKC'
'~$b64_logo_turuncu += 'F2ZEO1WjJaBiPH0WBqVN79IBLn7ZK8naGWkpZeW5FzAItBOFXMELXgVPyN05wu/OaCAjdPJ9Ml3wHuknEOvb1JHYlD179vBnf/pe/vXf/wUiGeWss87ip37mWv7pHz9EX28vuZvWqxTCtYqBWEQMlTRlKEtYN5GzYpkwOZny/JV7+aknHua/7j1D5lWaubrySfufWPIS4LorudLGbuA/LBMB/dznP9+75Jjjzlp5xqlvs0lS9d5n3rnYMUnEmEDeMBKuny8a3orBKDhcZ5jpMCQjkkjXOFKv985vIWUef7wMNJl2eA9/kHGZx+yx2Z5T3vgbyeJeUxvfV7HV1E62pVRJ2qadO8E79UZ9osZ5bbskc3krT9p3/9I/7tO/FpHZKZbMxpP4oYWpitzt'
'~$b64_logo_turuncu += 'U12dozg2bQyINIadNgZKwKXx7dlGDgoAmADuI9zPmWHMmeHOAgzNjGXrBPJHD09dl3VTCE8OWhozPLnp/NsVcd8Z06UGhzJPGHa+LY3h/UGMW7yi0jiafoP8YF0IDra/hgxO/65DT1rnB9HoPNxx0BiUg+3vR2ENGdQOwK2LD05Zay8wMSAYCCaIqMGZST4jv8cu7qeiA4yzj5wc44Ovs0hPpskEqZT5b/kXJsxeqtJPTrsTijLqmZia5BUvfwXPvOgisixDTFD4+MM1f8jY6Ai1Sr3Tq63I1gZ1lMj40AO/0BKLu5NY2F3UtCUScm8JSkU880qWgWabS695NQtPPJnJ4WFUaxx/7oWcML+PXW6KdmLJ1JOJwXnII8A5AYn6BRJFvQzRIwnk0gh0'
'~$b64_logo_turuncu += '3QULSrVc45OfWssv/fJbueiZF9FqtQB405t+kY9+9D9ptVsU/eNQcOqjbFn8FgkkNkW95dv7J7gm8Zh2jhtXecuFT+j3Ni+U7aPzGSilZK3ktQjX3axXebj5h/nc6IYNG8pf/ux1y1a99uff3NvbtyLP8rYISXBkA7R4D1iL8z54c96HZwAIsmnh/KwILsQ0AxWvw1UNVu/tnW9JyjtHRp5SKcSJb1jTXL16dfvne9qlrU/saiUpdSmXVUtJUnKZTk5kOpVkanKczcX5tsuG922aWNi4SmRGjzgR4Y47/in94m9+vPP+slPHZeU5LytPOYwd7HHfefRL4SZzVVziJuAqTjiBpN5eVu45tqbj42UBSCcmOg9yVm9rT6um+9hPq1XX8sSE9NbruncB'
'~$b64_logo_turuncu += 'lMfC8pOTkzI4OBjUFaOlpVSyPDNJaUrydlWzLNN2q63JgsS3Wr3Kvr0ANOt9umfPkG/Iu9p3Lb1BKs+uyJlnnpkfrah1YBaKAicDpzHtkR3JCuAaAV4pjeEbj2a/cbCkK1+WAKcAHyIAbc6R6/Bm2rpDftIYKqLrsw1PwvR1uCH8NRi/xqJH1W+QH6wLwcH2t2bGEj8sW71aTUMGpaFDGnKQT5n8/APbGqIHF30k/w6+M0/hIkeGqDEmDtRlU+ZL5i95Qm+jQh+TMkpOaO6Z+TZWU3pZiCNjr2zhbvNpylJHvY95puCheB8G8J9/wxuA0GG7Uqlw+x138OUvfZXeej/eu6CuryCmICSEozRxEjeNb1GWiximFCUxUDJQJtD+S+KpilLTjH4jXPTK'
'~$b64_logo_turuncu += 'nwbAJhZczuApK1l5xpmM330b41VLXZXMeRwGJ4LzSuZD0bgzGurfAEQxqlGzMBxQ0cncxBBmqVRmYnyCD3zgA3zkox9BgFazydlnn8PznvccPv3pz8SO4EV28cAHodDyTBPLnftSnMsRK7jJnP4kl189/yF+76YrDBjFJVe84+Srj/nrjWu2he7ra34YoRFRVd7//kb1yudd87JFSxa/0uV5boyxqj7KjgZtG6fBxRURjC/IJSjqxUVvFQ11lEyzmIJ3HkqIBaBarfXXBwbrj01OPuXz+Zl5+9PHd00tWHT+c09rutYCxfYI2En1Od61a955TKpiSz5NS835xu+feGLjY4/921V7TnzDmibAjTfemEzd9OHayK0bF776935pSa5JSZFEy2WrBltr'
'~$b64_logo_turuncu += 'i1hr9OrjzvEuz1Fb0pKx6uQy8T7cSMVaI9701rxx7Uzsonnqs9yIJGJSo8YYP0+PV+cckiTiM2/mGzUMhC+iMUZVVc3S1DvnwuzLknjvqwaSXL23ajOHy60t5Zqr6nHzQxDEeK8rl2Xfmvp8c9eeraNPfHj7/jMHLhvRxsAUq4faIjIrr78hgxIHy0sJ3lOb2QGLJ4w3N0hj+MY4EIYHvzFjht8YPOBPaQwHb6Yx/beuVidrZL02Bv4U+GJctJhdHsmKsoZ7oCCTTK+mjQEjDfHaGFgGnDPL7SpF9wC4vXu72hhYABwXl0vjthzBKyyue4ewHbezWxrDW6LHPCtwLJbVxsCxhK4HedxHxnTespNt6TpuBTZLY/gp675qY8DSGPKyRnx4PoRYP7gA'
'~$b64_logo_turuncu += '6Gc6Wjgzf1pc15nybDCdg+3+vLPLrvW7vfziPQXWJwDXstYArsfOuzjR9HggtyQi6qQug9zDF3nYf5N+Xcyw3UXbTCKqiBhyzajqICWpYLDczWcYlW3U/EAAQQmMx9QkTEyOcc7Z5/K85z6XrN3uKJr87fv/Bt9sUuvvJcs8joLGUQiDRTJHcN/iGYVnLhGJtW+BGJIKlAVKotREqaDUBdrjOQtPO50lFzyLdnMCWyqBQlIuc8Klz+Kx22+jaSEXpW2hHSOWiQZP0Ev4HQmDdSdWokAUTp6m/4ejU+/p6+3hy1/6Mvd8/x7OO/88JicnAXj9z/0cn/nMZ7pEos10HZZMt9JRhIqFDSMJW8ccx/cLGTA5brhy2T5efOJmuWHTuXmtpoN7R2uXAZ9Y'
'~$b64_logo_turuncu += 'z/ofxpRJAL3tttuqy5ecdsYpK1f+cloqJbHmTTr1bSLhiSyKFEEQr8YYIyLifZCeURArEjy2ojwiXDWRKAyn3lOqlHp7+3r6xh555CkRaPTGG5P/+vo/D7zol//kj3oXLn4tIl69pKAxtes9eBUTtZ+R3BgxU6PDH76h8dY1eqPmcBPXP3TT8tOufvOrl5x69mtsqXK8hoa/AhhjLT4Askr08wPfNoB0wHkTs60RxovPUDkgKiFxM/FZk+JyxNMBPJ0pnwpg1KuloBgrKiJeTPDMNAhah/2FKEPWbmej2SvyHY/ue9nDj6/f9o3nrRm8+SO/+ZH9r/+r108cyc/oAoPLD7/kk6x4Jr9czPKn5atmPK6NI2+sQdGDbnA/B9anzRw4Z1oBtI8S69Qa'
'~$b64_logo_turuncu += 'MqgzPKZi3UuARQSAmLn9mfsoQHAdsCFut5gMvAt4ByEkm3YtX+Qku7fnCILOvwv8RdzvrETVu7zrPwV+mgC23fvq3k/3sbcJSi33HqUINdGbNqFTgqCNgXMJudnLCR7+EqDM9CRo5rHMPJ7id53xmnnMBzsfYRrEdwHPTQBWsYq1gCW9IqFqHM1cIKlKL3vNY9zs/5UyddoyRctMxC9q0DPxktPnl1HTRUzKCA/IV0hI8epAPAaDtZY0TRmfHOPa11xLb18vo6Oj9PX1cf/9D/Ct67/GQG8ITSYCMf3WofwXLWyK8yrm+qFMILIeCeGusiUwJkWpmzDFnG+Vaks571U/Q9I3SGt8FMpp52otvex5LP2nv6IlypSBCa+UDLRdVEaREI4MwmLBg3Sq'
'~$b64_logo_turuncu += 'hQJHGNNMAKPiyhAB2Rhh79A+/u3f/p2/Of/9WGPI84wrr7yCU05ZyYYND1MuVYBQBF+UQ0SIxHtPYnN2N+GB3Y7je9rksdddlgs/ddZ6btt2vLazBVQy83zgE7N9OI/SVB94oPS+z3520c/8/M//Wk9v7wrnXG7EGKMaPLE4+SB6siFlqR5r7djIyLb16x/8/vnPOO8FSZKWUNSj09Xdwf2jQ0tVNarqy2mp2jMwOG//2L4qIXczWxNE9G8/81770p9516V9i455vU1TMx2S8/gg9ZaohvsXO1FYY22S4+sj1TTlKvwX/ubrC5ef/swXLj3zgvdWanXjXIwiRA9VOlItXd+/ol1TwfiVoi5QCfzc6PsXyNWde50+g+6zCZFsr4gJyxQMVIJ3h49q'
'~$b64_logo_turuncu += 'CEaMoKiPJCyN3rTGaFG5Uh4Ajpu3YODipcsXvfaJM9d/rvnx2/763/7fZx/6+cZPjByKrRo8BPHaGKgBFx3kKLuO9MBVCaAyDNy0Zo34Bl2w/RQsAqRrNAYWMp0j654EHcrrKgbv70ljeFhXq5HGIQf053Rt60hWLHOrNIZzbQxYE3KVKXAlYYBPOdDbnXl83YP5nfBk7/KQO5++N70ElRZhuutBsa9iQ93gmgKbmQblmWB/mBNWoQGCOG0MXEkA8RcRRK5nntPhvOCDXYeD7/LQyxY/izZF75fGcJgVXwseVhtUn+U1j0OVxYnjBv0gbUZJtIqzLbTwr+IX2+OpM59BFrPR3MIuuz6EJ7u+8MYIqp6B/kFe/NIXH3A8133844wO76eUJljRqCcZ'
'~$b64_logo_turuncu += 'qP2JgVSkI6OVCuG9+EoErClo/QX7UUlEqRilZj2DZWWpcaxcNsDKl7+avN1GbMgVizV4oO+sC+g/7jiqeRtrDZbA3BS0o4iSEArB01g4niCkxkhiILXBixQKJRU6lcQ+d/RUanz9+uvZv38/SZIwOTFBf18/L3pxuBbGmqDtGb02oCAURoJOTtZyrN+r0A59HVCl6eDk3ilecfKDZqpdpubLz/rK2yj/ENiUoqryd1/4Qu9Lrrnm5YuWLn2Vy52Lc5FwnkTP09rgxnR9nXKXt++6++6vfP1rX791fHxiyFor1kgnYwnB240BaIi5OgUtlcrS3zuweMeOsaM9ZlXvZUF9Xq1/+YkXJ6WSUe/beE+e52SZCz0AUW8MXkK7Hq+g3jvdveWJjfUFK0pA'
'~$b64_logo_turuncu += '0mr6RQtOOPXySq1usna7jXfOexfSs0acV+884rz3zjnnvPfh9/gq3hcVZzBO1XlVdaBOVZ333qmqc9571eKl3nvvvXqv8T+v6oDOtlXVoepQfJ7n6kP83DvvnFfvAe+d96reqVFn1Dh16vIsd3nmcpe7dqWamuNXLr32lb/03Pe1vT3lo7/19Vpxz598RTvKHqcTcnCOg+emZs62i1n1Aw0deqIIQh/tDT2EXdi1j6Ox2wC6yCRAxyPxkURT5N9m810qlrkl/jTxBE8lXK+DfScPVvpggW3A/RDIJrM7nc59OJvA+ix6KXZ3OOguu1CmOyPcKY3hqdizbnbhUI33sDGINgb+jFAW8QqmpdDa8Ri693ewMo/DvU/X790AdqhSEUcA1zuAf9LGgDEh'
'~$b64_logo_turuncu += 'zCH6G5XnHmPEnO7JVNWZEmXu5Xo26x3UtA+R0JHbGNsJp4RJqqeq/ZTE8ID5DJIAMv3Mew3U+fHxMc4660zOOP0MWs0mpTRlaHg/X/7SF7DWkrsMoxHYpAA07QIzJY00/pIoZeMpGT+9jISSAKseG5epGmVhxbAs95zxopczsGIlPs8xoS0ZiEHzjPKCRSy66DJ0SnEipHH/ViDVmMszYT8F0KYGCe9LpyQhkcKb1KiGEkCyVq2yadOj3HrLrdgkIWuHkPiLXvh8jLEkNsXa5ICJg8QGLkWbHnybh0YUmoJzAfwSCfnB15z1iDmtb7dKe/DkB7555ekAq1n9dAGcAHrr5z/fc8oZZ5xzwkkrfsMYEy6gCA7FGYklD3TyrBIQ39vE2t27dt+6/oH1'
'~$b64_logo_turuncu += 'd82bN685NTW1H2JOTkSLAvBO70CCXkwgm4R99PT1LWnmeUVV7YwH+rC2bt26tGf5WfMr9b5zip0ULFWZHoMFMSLWFn8k7VZrfPf2Ldtqi49tP/TQrWUzuHhx7/xFpwbv3RiVQmGzKzSS5x2afvgZbqRRRFQERXKfi1M37fN1UftV1RDq4UNzxNjBp1hXYyIPYtw6UE6lmIt1+iqqxuVU8F40hGIFh3jx8RETEcEomiiIc661YPHAs1/68xe98XW9r+ktwqdPfhI6YHARwTuYGTo71DNX3LPb1sTi59new0NaY8jHEG23ksqRng0lAEiLAuBmrNPQoSLndQqzJ9EUHuoOpgGu2O5VhEDSwcoMZMar8Apuk8bw3tWr1TyFicCzCCBTHHe3dubMV/FZ'
'~$b64_logo_turuncu += 'cS1mNWZoY8CIiMYc238SQrCe6Y4N3W2QjrTvw72Y5XqFFeHc35TG8CQ6hIn5N6wmKw2yADRPKDHKTu7hU1Qoh3yQUXJpYejyNuKm+1jAkDzORr2NREt4zcP5Rqmm3OVkLuPSSy6hUqnQarepVGvcfeddPPzwBsqlEt57TKxZK5uo/m9ibZoJUlsVE8SQyxJEk0soVWLOzUwLJaeE30sGeq1jUSqc9JOvC1c+SULbGol97VyY+PWd/UyyqRACMuopE8gpVQsVq2G/BkpGKRsJ9XKFF0nU5o0sTiOFSHMINXrvabucr3z5KwAkaYLPMp550TM58cQVoJAkyfTEAWI7ndB1wPkw+Xp81NPKp6XJkiTseN58x2vPvTefdOXSvrFF5wE8TXk4AXTbnXfW'
'~$b64_logo_turuncu += '1m1+5JjzLrroV+s9vSc45zJC7odOyXscsrR4zjwqRuzk5OS+u+747qeXL1u+ITE8MTo6uo1wfuq9j7GCaJ1ygeLPMNBWavXF1XpS4+DewqGOm02bbk0WrDj9+FK5fHq8nqYTzI9oEcJ+YDxYa9VYI82p5tZtO3fsWrB4xeS+hzf3Ljzu5BPqPT0nCKJiRIqRCO/D5KMrjygd13V6XCpECIr7W/RUDAcaMMd05ZZVwBQOiSoqMXypXf0WY4oz5KcVEUsB2xTLeg3zOA0dN4rnplOLKAYLYq21znk/f/HAq/6r/okzWDNY4/AhpUsP8f5B7wPT9+2WQy14NNbxABuDywkeS3Epjrxq+Lo+AjwIMLONTeNAEK9y+Pq3mXm0O6QxvEsbA6ZLyuwF8efM'
'~$b64_logo_turuncu += 'wfhwdtOMYzmyTdfbdXudR1o/IYD9rQDokWv2FJWGDhHD1B8DfoqQW4TZkY2O5jocjRXh1g9JY/jb2hiwska8WcUqABKtXlzSmnicTyjxEDcyxT6q1DFqyaVNLi2K+WH4khgQ6GWAjf42xnQ/4g2+mDzE08hdhiA8+9nPDnTxWAbw3Vtvw2UZ1VLa8cRKJuS/ygKVqBFZNp6KESpWKEv4rGqEuoGaUXos1G34vBZBsSLQmwjVlmPwGc+k75mX4fIcSRIKdFDnUOdw7Sb9Zz2DWqVEyWXYmMOrGaViPGUjVBOhYpGyRUpGpWyjl4cPxy3FSzrhTKsOUY/LQ7Tgu9/9LhNjE1QqVTIPCxct4vTTTqXVaoc+cYRByceBMyjIFMxNZU8TWl6oJJCWwCZg'
'~$b64_logo_turuncu += 'U09by1y8cpMu79/Dzubis8NVX/V0PDSqqsmN3/3uwmdd/pyfnL9o0cudc5kgJmR0ipxSAAiiDHeQHlOMijz04IOf3Lt/7+0XXXrR95JKZTfKjrjlaXDsekLDyH/g81+plJfZpFRdt27d7GaY8ZjGdozV5i077gybpEu9d77gBXdmZl1eo8eTu/BcToyPrB+fmNx38Ute0tq+b8/AwqXLT7FJMt85FyOxghTEokDcEC2+uAYshRB4AKsQx9Ou8hY3rX4T85DaOXc6nwUKi3SOWSB49tHBM0bwcSKF8XE9ievK9D5ic93uCYS1FmMNLkQIDKq+XC0tOuOS458JlGbW1nXVv/UQcjzFzo54O5gWH76z672nbtMe4MXAQkIo7GDHMpOoUAzgt0pjeDLq'
'~$b64_logo_turuncu += 'UM5YoyPPddlRHFGxTtHc1EQVlCUc2IXgSNtICGDxHThAKuzwKzYGjITWRccQJh+zAfyCmPMg8BCAzIZc0hg0MWz6z4SQ5BRHrg/8YZsnRBQ2AL+vjQFTAL4p6t9SVzkvzPYsI7KdR7hNq1pHSEgkIWNKc21FtY7wZUkkCdqSWmM9NxfTyaCxaCJBxBiccyxYsIDTTj+TiclJQtFzi7tu/x59NrAEq9ZQNcFrq5lQnF0RDX9LALIaSo9RagZqkUTSm0CPVXqMp9cq/RZ6DfQZpY5SGleWvvoXsOUKuDzMnl1OvncH3jnEO3Rqkv5Tz2DpytMZyD09qQmemwldBmomeHMVo1RFqdvQnaAsRcjUx99j+FIC4zKRMLDhHVWbsHXzE2zdtiWEKbMM5xxn'
'~$b64_logo_turuncu += 'nnUWWd7E5Xmnu7f6EBqfnuqE35oKeVIirZVISmBKIAlKO9O03OaZx9/HnqnktMTAWlb9oGUCAnDTF784MG/postOPOmUtxkTqIYxNNTtLwRmqTowoKreWmt37thxx/fvvPO6c865YMMxxxwzSZlducu353nup0fgIOStECdP0rX38K81ybJ5CxYuYM+eUvexHfLARVRVzURLe3vnLzo3SdMKGKeqEjwZOi5cEQ7WoJoj3jn27d5zT9Ume9myxTipzp+3cOHp1lrTjRBGYuPaUNcembN6oDdXHKhOJzvEWjrSKJGB0l3oXtSFemu7aisLypEGxcwufFAAYzolNKHrR9dnEvRAk6g25zth0enHo9iFMYb+eX0rgJr3PmF64O5W1j+b0E8tZ3ZeU7Gj'
'~$b64_logo_turuncu += 'e6QxvP1pbv55xYx9HGmQLT7/74N92NUep4+jy79ZAsh+Z8Y65zF7KbMClB4FNkIgfMxi3937eymhg/ls9ldcs5ukMdw+KNjPPMCQo3M0Bt8K/CxPZoXOxn6QyU13Lm7m9lrAW6UxvJ/wTQpfjTWIX8Uv96Dm5IwWiSTyqHyXMdmFoawmfunaZlI8vvNVC+ZJpUSbSXakD5MmpThuhC+8MQnlUlm995x++mmcetopVHt6GBicR3Nqko0PPUi1lGLVB6/LKGUTcmcF2E3XswVvqm6hP1H6EqW/BAMlYTDxzEuUeYmnP/XMT5R5iZK0c8qLFjP/qqtDmM8mYCDf8ghTf/zOcC4a6vnSwXksv/gSFntYVIJ+q/RZ6LXQYzx146kJVE0AtAraAeOqgbLV'
'~$b64_logo_turuncu += 'GL5UylZC+NJE/SGB/lqFbHyUoaEhkiShp6cHay0XX/JMlNAXL48gV4QoiwFKrEGSlEwteWqhlIZBNAmxK3E5vinyjOUPs6iy7ZjsD1aXeBKt7+gfJtUN5U2PbzzmnAsv/qV6b+9i9ZqLMcZExmER6jM6zRB0TlVE7NTU1L77Hrj37485/viNF1544QhAf6V/vNlu7vHO5UF/OXg5heh0CAhMw6aJnSTSNJ3fPzC44JGRRw8EhIObAGzcuDEdXLBofr1eP6v7KyEy3fn9ACdFjBprbLPV2r9r186HFyw6fux727envQODC2s9facXS4UkYAB00SKkrLH+L/AKPCHmKF2hSI1qPuocaJAIt9PxxO6LHn56P00ojScQWTli5cCxKM8dOF8QM0NkhemQ'
'~$b64_logo_turuncu += 'qFMNU3ORTlsm77uSNJ10IoihD6hx14HPTle47FLCoDYr6nqXhd5ojcEfuHdhl5JKUaoQ4rOHt8JDGiWQEIr3OtYF4ucyexAviCGPEYkhXdu9PB7X0ajhfF8aw5OrV+usRZq7PL0XzdjW4aw411mFjQNjcshrY+A4Qpfl7tKM6cUObd0kl6fyyg/xfkZ4Hj8gjeEbOyAcLQGo8sx+xS3M1eGkZTZzHykJThxBV8OMtnSqbcQuCMH/8IXOJMOoYbM8zITZS9mWEN81zxVUjJAYy+DAIN/+9i1MTU5QqVbYunkzw/v3U0kTUvXB+yEQM0IlpHZyWBBYdSUTcmE1Cd5VPtlEPFT7UlITmIxlo/Qa6LGG8ljOyauuobxkCe2REYxN8T09TH71U+y57uMc'
'~$b64_logo_turuncu += '/44GyfLjsXmOAZY+6wp2fOyfMcZhbBBoniLUak3imBCl6ZWmN7Ql1sNZCWEeQimBFyFXpUUgSoiF1BiSxJLkCZ+/7r/YvGkTQ8PD2CThoYc3UErLoGHgDbwB7QqfEVv+WNQKmgpYUKchzemDr9fKkWN6Jjh/0ZZ5p/zzef3Anh8A4URV+bs//dOe5179kmsWL1v2LOdcLkZsECUJMbUgLyadfmpIiGmKiGzYsOFj+3bsvvOnfu7n9sS3tFar0ZxsjnjVpoW+xFiHevHEgT0+lqrFdr2IiE9LpWpf/8DSnXu21ICxw0lTaaTuP/HAAz2Lly4/vVKtrnTeeYIEDRBlB6KnFdRTgj9ljGVqcvKJPbt27r7qxS9r3nnrrYsXHXPMieVKdVkIT4Yag6Iy'
'~$b64_logo_turuncu += 'REURMao+IJ0RI4jHhQoIsWLUqaNo99SZFkpQddEi8CjhnhpMR8/Uqk67JUqnn54xqAtl9J3zRbun7OH5sWLx+E71RfEsGNWwrIJVHyHbk8d8p8t9hRDuOdBWD3kaAtOgMttHqxgEby5u0SzXO6h11WmdRGAnHo2SihBCco/FkOvM/JtZE7ZXEDVadMkZHma7AHdLY3hMV6thNU4ZtBydF1jYt+OxFDV0R9i5djdlPS++PZtwaErQ4jwo2D/JQlcEpwy8geAltpjOuR3u/Irrnh5mmR/U1gN/uHq1Ghr47sNJAHrSwQFxZp7F+j08xji7SKmS0Sq+AV/JpXWOFbtQUa/ixWsO3iFi2JB+HWM8ljSGqKTIH4nPc/p7evnOTTdzyze/GVX6Pal46mlC'
'~$b64_logo_turuncu += 'NbGkNuTMQnhvuq4tEd+h4hTgVQXqidDXbnPqlZcitT4euuVGWuJADDWgbmFR4lmyoMopr/05fLuN8TntNCGd2MeuL36KHW1l8Ds3sPCn3orLw3M+/4KLmb90gKw9gk8Nop4qQqZCWYM32TJKSzwtMbRUcdGvzTUUUDig7QVrDJlXvAmzaWuFel8P1334n/ngBz5AS4snxNLbP9DxgHLvQv5N6BR/WwSHRYwLyS4TmYYhtdlJ3KSJ9xct29l3ypaHBh+BPY0iIXN0JoDetHZtzykrV56z4uRT3hT1QQUTyqKLujEA9dP1VSg+SZJk27Yt37vnzjs/f9Z5520VkbwgiyxYsGByeHh4qt1qT5XL5T4EvAvbIA7gBUBFtARFbWKp9fQt279/SI50SkV4'
'~$b64_logo_turuncu += '8rqPfGj+WStOuLhUKg2qaiaxwSlEvU8RrGrB5uzUlI0MDz+ONVPLli1jrD3Rf9aiRScnia2hmhkR2wHjzikrEtru4PExpGptES401nQa4xahTGNCQNG5wBUNfxWC5GFC50Q6Z9ol3aYYgwXb8fRMyNmiHom9FgvTXH1Ex8DLjLfXRJ/QBZYVUvTnA3zuLZCsq0znO2MYVmN7nAuZHrSOZIXX9DgdD27IH914f6B1gdAlhALi2SqpFLf/DmkMZzEkd4AXGoghTwnEocgvyqAVGc6imkhBgJmtdzlBAXCzrH9rrEaiLNdpBLWU2QB+Uez+fRpDWxTkMLWA3aUTfcBrZ5zTkcAtIVznmwj1doVQduHZdn+ZhelofvG3MK3I4ma8LwSG6t9LY3hs9Wqe'
'~$b64_logo_turuncu += 'xDpNAEqaDKC+KojfKQ8JOCwVlDxR3LiK/6JX/2wfmZE+fhnbeZTdYwKbJ6RpCVHI84zMB2JFKgZNUyqJpWptoNJ7xaoiWQsXQc0kULJBU7JwAQu6f4Xg1VUdVAXSETjjsrP5yX/9FPT08fnXvJj1t95K1mtQF+TByq2chZddRc/5l+CaTbAJSa3OxPVfYc9DD5DPg+Gbv87Cn3orWIvPc8rLjmPR+efTuvNGWlZwuaOshqlWTp5BRUKRRVug6WHSQ2YELwaHoY1hyinOQe4cLtZzGVEkN2QipGlCzVokU1Lv8WLJWi2MMTjvyfKMdp4F/18s1lqq5TJepTMB8JkHRyfvoxpYd23QlYt2VX7jmXf3f/Wb0FgNa2YzDZzxUOpjj1U+8rlPHPuS17z+'
'~$b64_logo_turuncu += '1yq1+nF5kOMyhkAgsjaODd7ixRf0dLWJNRMTEyN3333Pv81btOjRCy+8cKRQ0gCoVCoum5oadt4Ni8hi5x2xqPiA0GOxvOi0xHa1UlnmJqmr+uRQslIRQ3T79u0VTLJ4wcJFZ5mYAy4WgBiSk6iiLBTd1SXPc3bt3vlYfWDh+KZNm9JK0ru4v7//NGMMPg/wNZ1ni2HHEEcunG31zpkHH1y/bu/efQ9Uq9WWqto8z0suz1PnXEVESrlz6aJFi5addtppK6y1AbhcJxDZ+VdVxRiJYBp4k81m069bt/6hkZHhoTQtqzG0BDIFZ4xxgEnTdP5xxx135qKFC/uc8y6WCsSUX5c7FycVwcLP8fGpIcCzvuvCNgYNQYz4QoIE1Myi6kOZI4DPbdIYHtXG'
'~$b64_logo_turuncu += 'QEIDV+Rw47aFxpDSOAhjsBFDb1GwtyGDRhrDxb1/PQcOjkeyYvs3HuzDLk/oaIghEM4vZ5pqX9iFwDxmd62K/Nu6D24fegRk1gXXXYB/GdM1aEcC/OK6fSeSUxIah2nmqkPFtSnUSYpzmo3ntg94nTSGvzqL03nKVty/me8nAJn3x6aUpM2k36uPm5QygrhESlbVf2uovPVeyWRA1eG9w6vDac6xxx5LrV6DqOwvIsH7iIoKYoTUJpSShDTOWsU7rMup4alaQy1RqsZRkZyamyLNJlGX4QgNTWuJpWItZZPSk6ZUSmVSL1z+tl/Ft8YwxnPBa3+K/d+7ldFUydSjKsgUzHvu1SHvJgZJK1hg6LP/gVql3GdorruVbNd2zOLF6MgQtneA/mdcwtDt'
'~$b64_logo_turuncu += 'NzKvCtYJzXHP/CXLcOUqmXeIOJzLaaljMs9oOwcaQsRtUSY8jLiEKamS2SouqSBJBSeGqVyZcp62QjvEupA0xRobky2Bzu2866jvG2vZvWMX43uHKdccNsvweUFACaOWKTq9ItpXa5UuWrG1n28C6496qiyqav/zfe9b/MwXvuh1gwsXvNzlLgeMqoYaQjM9ILqoGmWNJRYZ262bN396aPfuu17/C7+wHSgADIBzzz23vWHDhl0+z3cAp3ZinOEJLWCO0AQ8ejxx3Vq1ujgtlapHesxB2Lp1a7Wvf8Gynp7eFaqKFRGnMSCoesBoE3woUWutGRoa2r9v157HFg8OTm7dunVe72DvSZVqbaX3XrVA205SLR5vbNjsvWqSJPaxxx579IYbvvGhBYPz'
'~$b64_logo_turuncu += 'Hy1Vq2OpSKbWKmBxrkaeVyed67vvvvsGFyxY8MZly5adm+e5N52zL/ahAdSKsKp6TZLEPvLIxvu+9a1v/ufy5cvHK2k6UqlURiRJ2qqqzrkkb+XVffv31Ldt2XLVC174wjeUK9WuOxAOOmgQQXQcBTUavtvK0J6xx4Gxs15zVvsgOohXMa3qf7Bn61CA8zWAAE4zVmtEX7hxsHXlgGXWTBdg/3k8lozZe28psIWCYDLTk5wG8bMI8lKzJWqkBMmvu7v2BdNM04Plqg52fADfe8sHJZuZR5rFMQA8Z5bLQ3Hni/KAI00UDuysUCw/W1boH0pj+KvaGEgAPRgz9EidDgAaTz6WTu6xIYMcygMN8WWTLyy7OsPyiI7JTjWkqOQhR6H2E2PZ8JQgCShe'
'~$b64_logo_turuncu += 'PWIFzZR//Kd/4qqrrmRqqkkx0/SdWh2JCh2RcVactQ9EFeM91gjWNWFyNwxtQ3bci3n0izCxEYdBTRVTWYr0HYv0H4sZOAatLURqg0hSR0d3kmf9LHrWs1lx+omyZ8tjjFctE1OeyuJFzLvkCnX7tyNpHdPbT/PRdYzffTPpgOBLQmt4N5N330D/864mH90BfpLKyafhHPSVoeoVX1vAhf/8b1TrCToxAs0RZGo/ZGMwtQsd2YaMPIGZ3AzaRL3H1wfQYy7Bz3sGfv5ZMHgi1BaQJ2UUM00Xl3CNinBcSAtNe7BZltHb28sv/sIv8JGPfpSyLWFjuAtbzOwjpyAG+BIrklpXP8LD9ySLWT/9zmc+Om/pySdecdyKk9+UGKvOeym0NaX4P9zGkNNB'
'~$b64_logo_turuncu += 'cM57a00yNDT0wPp167582tlnd0KTM2SfnHNucqrV2g3BQ7FYcZ3kWwREQTpJpsL7q1aX9g8MPIn8cDDbs2dPz5JFi1ZUqtXF3ntnJVSJOQ2xOo8UBelqxeI0KGKOjY5uGBud2HnOBSeP3HvXI6cdt+KEk0uV8kLvvTPGSJEb1E7sMAARKoiIOufYtmPb95ctWvLwGeecc8uZZ545NX15Yd26dbUsyxJrbfn2u28/Q1UfIRAa1MczNYQ8bkHUCisrRgKBZXR07K7F8+ffc8wxxzza19c3tGzZstx7r/v27ZMlS5aYRx99NF24ZOGxmx/fvGhycmqiVq/34XFenRAnTIFg4sBLIMbERPvk+NT4ri37NwJjM4Y8Hweooqh6thOnos5qRBsDK5guxO0M'
'~$b64_logo_turuncu += 'BxSP0fR2i6tbkAqE0BpnkKAK8ouE3NbBPKOZx1Xsx8Vj+Zo0hvcGAJFDAcjFTIfPDmCSHsS6mYjNKDjswtdy8PxDHNPh7DtHXmTaAiNVvAa5skI6bbbAsx24Czhy2LgxFJMIg7MtDyn2sQ/4bJyUKKBHqu3rBrsD3tchDS2EuvOmYVOH83QTAA9lKwnDfrNm0qRMRcGnDrel6nu/ol6OVatiMBr0EoMeXr1ao16rUylXwhOhEcBkWoljJh/AqOJdjrocUQftDJUEjyLkoC1ggtQkIG1wPWhrBKYqgWKtJjhMpRZSrqKuSWnRMo698nk0//3DlPtSesebnPCiF5IM9Eo2vAeptdT09jPy9U+TTU7iepNAyxHYf+tX6L/kYqQ5hG+PU57fi/b10W5P'
'~$b64_logo_turuncu += 'kObKCa99GX0LquS7tmHyNpJN4rWFcWNoNo74CdSNo3kT9TlGPUYNmDTUGhkP4lGrUCohpTLGluJj6PFuus6tYLkV1m63SdO0w45YVhd6EhhvBXwLY1O4ylKwEgSsd0dKjD/JBPSxxx6r3PHVTx975U+89k21np4FeZZlYoxV7Uhn4RTU5SKIBqk2VATTbremHnjgvv/q6a8+ePHFF+8EDgC3mIfT/fv3jzdbrW3F+06L1khxAQ1pxS7BahERkjRdMDh//oIvbv9iynTd0wGDT8y/2c984hMD808//bQkTUvOucypRpkSKY6lcBwLuoeoevbt3buxVEmHoZ/cteYPDs5fmSZJmmd5RqDXU3ypOs932J4KmImJyfGxkbFHe3t6dp911lnjBznGcYAH'
'~$b64_logo_turuncu += 'HnigZLWs5XJ5abw6FN3dCwFygwl5bDp4b6emplp79+7daMvljVdeeeUTh7qX119/fa1ar9okTcqAd+qk2+kyxoOLKjQ4RKwaa6U53tr82qFrN31RPzIFLy/ui0hDNLLnClLHbAvug+cKHyWEzrTrVeRfCoDrzqvANEtOCAXXNaYJH7MNkRZWKOB86pBLTA/yV8Z3ZgNMxTEU9W8SQ34nEggfs/XeUkIbodtnHMvh7cDQ8dF4nQmBFLO36Jxw6IPT4pxOYPY5xenVIZPGcPuISx7RhDVAzJ3qbEtNEgCLMUrGsGwlKDEGFhj4r93Mfwwv5aQV3udeRUKDUwkNK10kRLTa7TAAquK8DwoJ1iCmUMiX4NnEwmrUY9RhNIdsCm1P4NuTmPYY+Ba40ENO'
'~$b64_logo_turuncu += 'bAK+Cdk42iyHma0AmqOuF3FVTJLCPph3/vkqH7eUnZPB+SWWvuilkOfhy6wtst2PMfGN/8IlMNpUcg31dCP33Ybb/igiBm02qZQN8089kV3fv4+epfNY9Kxn4nZsxLTG0dzjNYPWCDq2E53cBc39aDYSasAEvDNoLtD2SO5wWY5mbbTdBpOhseGnxGviImtOUMRYrAnXTVHyPMO5FO9CePy4euElhxq7zlMm2kmt4BVXCF0dxdOjqvIf73n3/Etf9uprFyxeernLXSZBYj8M40aCn0GxLy2IE2qttZse3XTztid2fO+Cn71gU9zmk45BRPRDH/pQe3xsbFe73VZjwnBeVNUVXx1jE/XehzoCI3jvfZokfQMDfUu37th10AGj4y1u2VLShCU9vb3n'
'~$b64_logo_turuncu += 'FrvtHEwRppy+cEQKqGlONdtDQ0M7egd7hjZv3jxok9qyvt6+U8JxI4qKia5OxwM3gfPjAGOtGR8f39Ycm3xi6aL5++IxdRV3g6oaQG/72td6Bgb6B0ql0vGh43noR2FE8MbEEK2LOw7EG2utTExMbN+3b9+Dy5cvH1FVaTQa0mg0VLqAG5DrrruOE044YV5PT085z3MnImLF4OMcyLhCKNzi1OFdjjEJI0Pj9y+Andc0rmmxBmY0Az2HkFNqc3TgUnhgPd23axbrdFsBiIW+4qH2f7DBtwgjfveD24e+pSAzvbeuQXw500zEJ02gDrKvhKBaf/uMzy4ltInpZhoeygrAuRN4/CnqdF4Rj7fwVGdj34g/i3DlwW0aRM8B5jO7yUVxLPOBD2tj4EtM'
'~$b64_logo_turuncu += 'E0S6vffuiU6x3gEZBAJojxH0OTdJY3gIYLZh3ASgRTObZIoR2a0lTRQMTtQDXwLEQ0tV24rWjTVYSSglFQYHB7DWUqseITVyWOsDJmEygVIOlQw0ZiQSgaQN5QlIkyBfmis0p0D6gQW4VkremqLvmIUMnnwSo+s2MP8Fz6K24hTy5ihiyyr1OuNf+iR77n2IfdUSI80cFchKBrdpKyc+dD+9p5+Ob45gTY35564ku+tejnnOFZTqFj+0DbWKrVQhn4LmPmhvgdYOaA+DnYCeBNRCJlDthd5BGFwEi5bD4HLomU8gfc3eSmlga1cqYb1jauE5MFboLjsudOiD/CDYhKmDbe8QJoDetvavKic946JnHHfKyjcQK6oM4AvGnwYfK8pOqWonL5Ts27dv'
'~$b64_logo_turuncu += '8/p1D3574dKFO1bKynYxkM/cj6ryjW983o4Nj43muWtWyrZKkD2RRARfhLljDjd4cIoxxiNSqVTrxwwNDfUijB9q6Pn6lgd7581bcHK1Vjsx5gVD6/UuH0Yj0EWvWRNrzdjY2O6xiYldS5Ys2b9z586Bgf6+5ZVKZbl33kVYRAMBqpMYEyeKNRBJLKPDI08o7V0r5s/fCxwAbtFURPTzH/94unTFihPL5fJi732gCwmxK2M4LN+1qsYdToyNPdRsNh+/6qqrJqN3rGu6WESR7GOmpqYqixcvPi4JggIKiJciPOnjaCYUJQyAuCzXXZv3ff+k4EkUTLzuq3xBcTgcXdgNDl4zd7A7eLjtzhz8ZmPd2/vzt3xQsjc3Bp7cvXt6EL+IaWWU2dS/JQRW'
'~$b64_logo_turuncu += '5pbYuqc4p2cdZr1D2Y3SGPYH7S5+cJPYreBoyhEKUG4Syza6mKNHshVd25itOeDq+PpBrQVsjWD5d9IYfiR4n4f35BKAPX7D+ICewCQjYRwQTUXMTluSu5hC63ZgbMLva2lH6siTpgkf/uC/cuzxX2eq2exITME0vR0lFizHvJELIsTV1NBTTijZBM2buLE9uJE9pGPbqU2OUiGlZAwV26aS5lRKk6RsQ0jJtYIlJWlblp1/EoufeQHZZBljleXPfgab792gS5/9LAkg5FUrvdimZf+X1rLfwa6W0GoJGGVMLWPtjH0P3E3/yhNw+Rg+c/Qeuxw5fZCBiy/Gje1HJMePDvHYl+4ly5vk4/sYGtrPRLsZPTcFY8hjjVyrNEbWez/Stxvtuwtf6SM3'
'~$b64_logo_turuncu += 'ZZoYMh9UBlWmQ1wYG0DKmKjd6cidR31OvaeH++5fh4jl3PmADQLQRgppq+BYacgaiAOfldMpaLN2dg+OqmryT+/+jXmr3vbTb63U6gtdnmeIWC9CbMYdws6RwBNXwlorrVYr+/7377olScxkvW4niYP4wfYD8I1vfCMZnRh1zuUtMZWqeo8VwYeuZ4V7KMHTCmxNVdU0TWVg3sDi5tCQDUHMA3cRw5Py6U9/et6JJ554XrVa7VPVnFieFjFNp0W2gvZkQdUfHR19LGs2t5TL5bZzbvG8+fNXlsqlWB4QGjgVCaQDzijEOiRrt93Q6P71SaX0xJJzz53k0CFU8+///u+DZy5YcEG5XE7yLM8LmmnR5FUklIL7wks2gneeXXv2POS9H+bgIdri76RS'
'~$b64_logo_turuncu += 'qfT3D/SvBDohbxNvpBYPi3TCtCpW7NT41NDjD29/+FnQ7Ga2AhoH0Uu79nO0drB1nsp2jtZyQk3fZ1k99LnVijlM7g2mw5OzGcSLZW6BwGYEnDYGyhy6ldDBLInHeSPMvjxg9WqVNWtECcBzBgfvVnCwYzaEurGHAI6i99vSWS5X7KewNkcHigezYnJzEvBrwM9oY2C1NIb/4Uj96xIAJ619o2wl16ZYQU0IlG28bSoJuoFNRpJKOumMQ9Wrqoq1lg998F/ItXWQzRY8rQBuhVlCnGIwDRJbEtPNmYY7nBihYgx1K9RsqGerG0+P8fQkoU7Oeago1Fpw6obNvOy4XqgtwYlj3pkn4S4/lZ5jFqju3oTYEpIey9hd97PjnjsZrQnDkxkZAioYHxqZ'
'~$b64_logo_turuncu += '7rz3+6x43kVI3oSJEZK+Or2veCVGHPnUGLYnZft37ubmD9+K9sK4h60Z7HUw7g2ZCrn6Tnte1e2IbgHCU9fy0FIYz0MHwqk8ThElhIm8D09BjiHrRGG6blJaYXFPldP72/i0TKrNDr8hDtlaxJURmxtbHYMJVp1x5AdLVeVv3/6S2tVv+pOfHFiw4MXO+RwRW3gf3oUJi1MHIhpq8rQzWN915533bdy4cevy5ceZ8eF86S233NKu1WpZlmW+Wq16gPHxcRGR1HtfmZycPHbfnj21ZrPV7u3tnT5AFVS9EJVGQqdv15XiglKpfEzPwv4+730qIt0XqhjcK8DSgYGBZ3SXB8wQPpkeQFys1VRl354996tzmyqVinrvl82bN/9sYwwu4I9Ej/XApLKE'
'~$b64_logo_turuncu += 'bhnGWDPVmty1b9/eu5b0zttagO2M8KSIiN57773Vnp6e4wb6B86CIpcXXESDDX0UlY6XJQGb7fj4eGvfvn2PHbPymPYMACq2j4hwww03VJYuXbq8UqmeGOsTjSDivcdE6UtFY+1dyH1aYxkfbT7+0yM/s23jM2/PYGXYZJwha2PgDMKgfTT5tx+lHWxgd4TQ5HbgN1gzCAwdfOXpvm0XH2Z7My0hfI07sl+xm/bpwJkcWh+z24oc5ePAAwCNNcy2PKC7s/p8gldWkGIOtd/im3BHIc91FGzNp1qoPZvnpTOZOsJyRS3cPODvtTGQS0M+eLjzCGUCku3er9u8dBItBqX9MKx1sNoMsmNy1OzYD6zwsTTJeUdPXx31FSLNYbrFC4ScWxQNVu/I8wzv'
'~$b64_logo_turuncu += '8tCDzQjeCoMDvXiglQfV/BRPWXxshaOIgVwskwZyE1rphC4BHtsH2/dOsff++1hygSEfy0jKNZa+8gVIaz/aHsaLxZaEHZ++jr3jjuGehCY+dM1UsN5jE2Hn45tpbnuQdHAA2i2MCGawjh96PAxi42NsvOn7tAcMrRIMOchLgnFgcyHzgoghEUJ4lUgWMRY1NnijDipe2TU8xpQPFdoIVGp1qvUemllO5jxtF8oQnA8TsnIpYVJTTulrcWxdyLyljBTqG/GJkDiKi0GZzIMc0azsri9+sHrOc153ztITT/5Na63xPvQIiFuD6HF22J2iwWG1VkZHR93GjRuH+vr65qk678Q9a3x8/Kxmc2IKbD4+Pu4A8jy31tpKlmX97XZervf2L0kSmxRyZHlR'
'~$b64_logo_turuncu += 'eG1C3NVFolLhaRRWq9aWJ0mtxgzR5WJw37hxY2qtXdTX23c8ClZVXAjbhSoKColoEAy5ekTETE1Oju/Zs+ehgb6+0V27dvXXq/Wlvb29xxEydNLBxBlfP42ojBgmm5OPjuwbfvTq1798lHC9DvplHRra2rtgwbzjq7XqMc65wKAxBuMgaKyAei9GTFD99J4kTWViYmLP8PDwjpWnrpzqPueZtnPnztr5555/aqVUnuecU5lWFMOFmadKzKGGMoxwnMNDY/cvhr2nvOSUmRMHCIXPfcy+qPpHYYcDjwLcWsAbpDH8uB5ipt8V5jqZ2XtCRV5vExGYuuwSQs6xABw4NOgUx3NvrBM8LOHjwAPveHpXHGnRLiuO4XtHsU5hzSMvclTHcLSfFZ8L0/Jc'
'~$b64_logo_turuncu += 'DW0MfFYaw3sOUtICxBswmY9MpKae2dgr2Iigxt6Bgwv4kr2Lu7OF/tjtJlHwwYfzeHHtHI18lCCtZZiueA19zFQ87XaLiy64gFf95E+SZW3KaQpTU3zq3z7I5Pg4XoLagxMNRdMKziutyG0IfdZCoXPdgiSGmvG0RNjy4GaWnD6A6iQmK0NagckxEMEkZZrr9/L4rbezPxVG2p4JNbS04EwobWvYM9xi30MPccwFK3GTY+Fc8pw8dyQlz5Zvr2fTlknGq8LetjLiDJMaxI8nvTDlIvVchFzj7yieHDUOxOKBiXbOy3/mdSxbsYKpVkalUuH7d93NV774JWyS0s7z2OA0hMVFQmgqc57TBhyJzcnb2hn045Xu/Jug4oRdrul2A3CEZomqWvqPd791'
'~$b64_logo_turuncu += '8GVvW/3LtZ7e4/I8z0XEdOjwDkR8p/80Eu4Lsd6xXq+bVatWPdurXhDTPKrOgTEakoGmyKmpAMZa9d6TJEmpWq72O+892vVQa6dLOl4haMTE6B1KkiQLFwz2Lvze+HgFaM8sQ9iz57HKvIGBpfWe+jyv3ocZV3wu4zWaBgZFRLy1NpmamNg+NLJ/85lnnjP6xCNPHL9g6YLltXqtp9OxXGIO8sBrdwCI7ds/9EimOsp0T6wn2WpVs+/Tn66deuqJK8ql8qCizhobGjEQiiU6CiVxbyaqpIyMDG/z3u9blC466PYLBum//Mu/9PX2959trDE+9w4IDX6MiQQv6E5IKtg8d+x5Yt99p8K4GPEHGSyec8iH6H+eZYRk9xjwemkMf/0IZQHF83cZAcS7'
'~$b64_logo_turuncu += 'BYQPZcW1+X5Q0FDT0I5E1FUztjsbK+rRZrVOV/fuOtOh49mwNS1B/f+7MPtwaLQnZrncDxqOPJIJ097zUuB5wHXw5AwCcUGa5MNVxsYTSgNBZIsmau4BmGIqpOXQx0N4Q1S9j9oIMZLvA7vMR829gLPBozOSoNpkcHAe7/qd3zlg59/85g1svf0OqvUaEmqJsCK0FVSUJAKR+CDflUb1CSU0Qe1PDA8+Psm52x9BeifQvA8pVYPMviq2PsC2WzaweajJ7h7LSA4tFTIktucJPmvLwdYHH+eYk0voVCvmPHLwGW5kkvtu3c5+K+z1hv05jDnDlIpmItJSyMXgVIKcBEG7svg7d4pXRzvPSSo1fvsPGiw7dnnnGvz+7/8BY81Jemo9se9bTEEVA50K'
'~$b64_logo_turuncu += '6pXz+3NwHml78ih0U2gMEi63twZylSfmfXB4JNIoDvWwiarK5xo/X7vytW+/ZmDholf50OPNahfiiBZeW3iutChOL1wCA5V6tWJUqsSw3AF8qANAwagxIcLlvVenoTO8D0QPQgoxpAg8EdxkeiD2zmuapgP1ev/CHTt2POnLrKrmYx/7WOnCZzzj5Gq1Kt77HLCF/FdxUkL4ljsCmcVay9DIyPpmM9trjMlGJkfqpy047aQkScjzvKsWLeKBTvdUUxGstdJut/3ePXsf6e/vnxCRwgM4aP7tP5vNvnnzBk6xibW5c957L4YwESj6viGm+HKBCWzbof37t5RKpdFjjz22XWyva9uoKo8//nharVYX1uvV04pzpTj/GK4tQqJB/Fmx1pqJkcn9mzbu'
'~$b64_logo_turuncu += 'fOThiX9voj8RPp9ujzOfo8sp/ahNu16GAG6PEDy3W7QxkHSpnzzJugb5q57Cvm8FOgorUcqq6DA+m9DcgWHO2QKODhWhjbMIjVlnIwpdXJ+HCddnVvm3ruvzXQL4FyUXT/VZ6B4hflBTgurMdYdawADsYuOOSca2J5StaGotyd60ZLYCrGdhIUvyoHqH+lhTEx4pjfokEaBiE9FY7G2MwVpLKa2ybv16duzYQe4cE+MTgOfkM89iKMvJEHIMXmzIQ4mh6Q1TGKac0FRDS214zwsT3rCnbdidC+v2GjY/OkIqQ/jWKNochuZeNB/Gj+1gyz0bGE9hxMGEN4x7YUKNTnijTWI/rVTYvXkIt3cTNB/Djz2OG3ucJHucLfdu5pGdjqmSZdwbJjBMitEp'
'~$b64_logo_turuncu += 'hElvdEqtNlVoAW2EtgotJACpCrk3tLywd7LFkmOPZ2Cgn1azyVRzCucc3/vu90glQSS0SUEC6EpUhmk5R69pccVixWcxr6mB+NF5TDqIJCA8AcraVYd84AXQdWvX1o656MVnLFqx8jeNMeXpTU1jVBh3Yyscr52nuisSjfEoIs47773zzqt3qurUO+d8eFe95upz55yGv1Ev1sbGnoakk7Gl0wNPuuA5Jr58kiT13r6+pVmW1cPpFvkrUSCRPF8wODhwBoD3XnxR1hDBtrhGPqrxizHSbrfbu3bsuq+np2fYe5+WSqXFg4ODKwiriGqolAtts8P96bT1Ce6WnZqa2rNnz85Hjh0YGA/rzUj6xRziunXrqv39/cvq9frKzpcvSt+5TnF3uLYGiBhm'
'~$b64_logo_turuncu += 'xsfHWkNDQ48PDg6ONRqNJ01avA+cy/vvv79n4cKFJ9aqteNjM9kOoabzQwNxxYZxyovA+NjEpteP/uzjVzznFQE8G8PF4wAhbHccs6uxOuC0Ic5Vnv5Xt5p8MaMvOhx8ELgsgps9HLhpY0Bi37Y60yzRowGm78a/i+tyLnACTwacQ4UnDQFs1oWlZtkeZ7pY+mJm39mhGDFu69LiPKLF62OA+4DPxv0VRfjdkwu6fs7GflBPrxiF+g63kFnNavMENzdF3HqLxWCNwq7qsl0xI7souhLJvV61oM+qYIp8kxoxGCxGg2pJbEbSOYOeWp29e/bx0IMPkdhiAmB41uVX0AYyrx2vp63QckJLYcqFV9MpTR/IGk0vjHth1BuGnWHICeseU2gO48e3oCMb'
'~$b64_logo_turuncu += '8SMbMK1NDD34MPt2juIqQhNhwgvjDiZUZdwTtpELUwh797cY3bkHk+/DT+zAjeymuW+IW+5ss9kLOzNh1BttYzRDaGkIU8aXTnph0hmaPogtt1VwYvBikDSlrcrFz342td5efJ5RrVTZsXMXGzc+Qq3Wg7FJ6AUmsSeYWIyBduZ5xmDOynpOOy+KosP97RqzI/IolEtPwGHbnapu2FB+6LH7lq54xmW/Xav3nKyqbUQscZAtmHehyJpO7ZcpgEII4UcDHoMvmkwHLqcYiyBGRCT+Gxucqxr1akTVGO8QDT3VsAYv0vEd48aiIk6nm7UmaWrrvfUTsiyrFaBR/Lzl/lvqg4sWnVSt108P2xCZFhsIgCQ2tmP1OShqjbHNZnPHzp07Ny1YsGDfY4/t'
'~$b64_logo_turuncu += 'qM2fP395tVpd7r1XMRKc2ALQuiauMdwZw4dDj4wPjz2xdOXKyXA/DpV/G5o3ODh4ZqlUPs455w2xZVBQSIjb7YRAAOONMWZkdOyJiYmp9UuXLt27Zs0aX5xzYdGDk2azObB44eJz0zSdFxikB3quxcRUkNCRIq6/d/vw94E9p7ykw3DqnqE/mzCge44O4ArQ+WG8Sl2/e0Ie7K8IwPYWaQzv0tBu5rADf1d7nPMIbMTZtscxBBbizPY4VxE8nG7P6EnefNd2IADOpD619jgHy78d6h4V5/WNQ3x+mB129vfrwDcJZK5S3Fcx4Sg4dkXt2sHa2+QHeRWfPVU7bElUchM3FYp0tyG8xmDFS7b9+keub+l0ZQ7Vcs+DramxzYicJEgmINpJcscwk4Qz'
'~$b64_logo_turuncu += 'DtOq8H1QBWMNzXaL67/6NZ7z3OfgVcmynIsvfRaLFy2mOTqGKZfIEXxUDzZFLZxXSURJjQbZPJWQB4pQXErg/s3KVU+06BmcCKUKCRgqPH6nMqowaYSpyGRsxdChgOS5oGpCtqyl7NruGFxk8c0cC2zYVOLOLZ7JEozlRscJwNv0QlMDyGUqXQBNJ98WLolBbPDM6qUS17z8GgBcLNy+647b2bp1C/19A+S5C5JmAUXCCKMKPufly5XUKlku2E7vlHgSMl0njQreySOHud+iqnym8Uv9Z7/sdT/Tv2Dxy51zmQXbIZJEsUnxUeMjsskVBa9YI+pVwYXQmsNpMWCKk453GYSZXffBYSmK9ySWonssRp0LMsbSqU8LywcHxGBE0Zh4rNXqy0sl6Sd8'
'~$b64_logo_turuncu += 'wVpxYUY27OpbfOyxp1cq1UXeOS8x4OfjcRfeXmCBAqiKCOOj4xtHhvZtveKqK8a/ef31S0844bwV1Wq17JzLjTEhVljkJFFEgl6odA33Q/uGHmjm+d5ly5ZNHUSerFPC8NnPfnbJaStPO7tcLvV5HxGeaezUeA+MGrzxHU9wdHT0bqfukTPPPHOk2N6M+6obN24s+5ZfMDh/3jlJmpg8zwtOCVZCpwswWAFHUdIjpjnV8jsf33PPWTAppnNW2hUuu5ijNyU07izuT+HNdc/0Z3pjBXCUmB6Muz8vPIU2sINQ+LuRoAN5vzSGJyG002msQWfTnbqLiXgVR98e5yZpDE8V8lzxWs0EHJmxnhzksxvDX4Pdnx1m5x1R6F5CiLLY1uHWV8L57aCQAzuK'
'~$b64_logo_turuncu += 'rg4hYTIg0hjerY2Bq4E3EMSuzyUozDwd1k3uORrvbsvhPkyu4ip/MzeT07w1wY5bLfdg7BRAIzSA8oB5YuTe4YHy4nsEe5IKXlXDPF+K3loU0+5AQZYipwJ5npPYhBtuuIHx8XGMGCYmJjj+hOO4/Mqr+OKnPktPTy95nsXcU7xfQeVBnSBeJUhT+TDUtYG2EZzAtnHP+k3KpecoWSYkFWVki3Lfpoz9KQw7Q7sAIxWaPgxWuSo+kkImHGzYCqed5tHcYNKUO9ZDU1RzI53QaFMh80JTFa+QI7R9lHPX4t4EpDceUpvQnJrinPPO51mXX47LMsQET+ILX/wSzueBYaqF9xIGZREh14QFdeUnjsvIvSHUO/Okr0lgsWuSqZly1fr9MAEHLxHQx2/6'
'~$b64_logo_turuncu += '98r8sy88c/nKM34pSVNc7iQnqNarqohz03qIJgQORSOdUMJMyEjoKhALhUWMqHEm5s3CjjweIjOy4JIU/meRb+2QZeJAbkxQ2+gI6URQ8RqACSAtlZaKmIHiKhTkiv/6j//qOXVg3umlUsnkzuXBa4wB187My+HjvSlC6Xv37l5vc7PPjowY503/ggULTunIhHWFGguiSkCAMJ4lNrGTU5PNnbt3P7B06dKJAshmXHMBdMuWLRVr7by+vr5TjDHifZwaxKW1OCih8AEUMFmrNbV/7/511Wp1d9CMPhBAi7+bzWatPlBf2t/b1ylwj9V1uGLegHZ0LtWrWmvs2NDUnkfv37Zp056PtNGXh21OkxjmMfseY2EHASA2E0BjhOnkfzfAFcv6GT8NB6rU'
'~$b64_logo_turuncu += 'dz5r6JA2ZFAP5eVoY8A2dEjXrBG/ZhYHCsETCld88Gj6thXL3Fz83aWCck7XeXQO7SC/F4Czn4JgMkvA6WqPcybT4dAjrViA/Z3SGN61erWa2UwAuk0awxpl21rAP2lj4F8J4euTCd5vESrsDllCuBZF17PCiytYqHVCzvQ0Qg1isd5sgK5Y5uHDHXeyhjUKsPuEPfcfu6n+kMFeKM7MdPsEwFK5QSX7SdXucyiI1/FfCQNW4cUAZHlOmiTc98B93HnHnVxxxRXkY6MkNuF1P/c6vnH9NxCb4nIXB0MoZKFsR7hGsRoaVHrRWF8WGIxNL9zyBFx0uiAWkopwz+2eB8cU32MY8YZJb4IX54Us+Ii4mFfS3Mqown9vFp49VKW/T9jwuOX+zaNIRZjC'
'~$b64_logo_turuncu += '0CSAXNMHMZVcBUcIqU4zJ+kMyGFsdDiTMzwxzitXraJardJsNqnWa+zasYPrr/8aIkKWZSAmcliDW1YywpBPeM3xnhXzWkwV+pPFRKL7FguaWDG52Id2nPCaDfCBgzIoVbX0wXf87OCr3/XeX671DSzK8zyTSPue5mEIXrQQI6a4jUbCrEagI+7TaQQQ80hFvqdD7NB4H6Xrex3Bw8br5MRHB1GLUU5UJPp6YbKgCg4VC1TKlYWpKS286667eojU5S1btpRMxcwvips75+F9p/caBMwwKIhVh7PNZnNyz+7dG+YtGhhZv3NnuVYvL+jr6zuecL4F2ZIiHmGMp8OVC6dhWs3WY9u3b3/40ksvPWhpRpFPzLKsVCqVBnv6epYHlmqYBAZPvbiUhQcc'
'~$b64_logo_turuncu += 'JrPWWjM+Nr53397dmxf29AwdbPuFbdi8oe+YBcecWKlVF6uq6z78TrpQphu8avRg9+8e3fKW9M17Nv7EkOODYVuNaRLDORxd/q077LZ1Fssfav2DWEeLUBo6JIVob0eEtyFudocYrPCEGo2BBUx7QrMhaiTAHqbzb4VdACxi9iooAtzb0KEntDEo0pidPFeX1/kcAjjMRg6ssJtmbOOoLAK5ACbqS94TXz+QxRzfVwgdybs7RBwqvFvch2FCA1sOsVwoDFzFKrv2kbWtZfLGb4jUL/T4HGA96w9AUkPPN1THRjC+1ysO1ISwjY/FNSFn4hG6a2IL2nueZ3zuc5/nqudcRblSwXnPc5/7XM4+72zW37sOYwy5aoiBSazG0uBIiIrmoacjCYL3ypQ6'
'~$b64_logo_turuncu += 'RIUSyj27YNuIsPx4ZWIy4buPOPYZodWyTGggq2ReNEfICi8rApH3Rg1e1g95to3Umb+gxJfv3sOeSCwY8yHXlvkAZrkSfpfw0ynkaBw+QyG016AzOdGeYnDhQlatKrJigjEJ3/jmt9i+fSu1ai/O5WEI9cFrEgUnlrKBnz3JgbFYk1PkwwJOSMFkDVfJAsZ8d+Wv/V1LV2Fl7QzRDVWz9neurT7v5955Td+CxT/h8twZMVZjXVsxyTcS69K6BotYtq8aPaFQNGw0Fj6ralHWUAB7DLUVSKhxG0LRyRofIK4DY10F1JrEDfnORkFFxXmnaZL01er1hWM7d3ZCSU888USlp6fn+HpP/VjvNfhokVmoGiZDaCg/cCh4pzax0mw2N+/ft3v7ycuPH9+0'
'~$b64_logo_turuncu += 'e3fvkmXLlqZputR7r9aGEg26PNbCTGDzKsD46Oj9w8PD20877bRmPO+DftHWrVuXLl68eFmlUlnovXdSsHlk+nrFO6mEhsFqjGFsfOyJ8bGxLRddcsn4obavqmbtf/7n4PyV808vldIeFxixSbH5UM4YJwreh0qQOB7seHzvoyfBSHf+rSGDdk0YhC+Oq+ccXf3btxUVGoNPaip6KJPGiGqj/6AI1e21hd+lqxhaDqsmf0ib9oTOItDNj0ao+PvSGN4Wcs4dYsgVXcsUAHck0Lp9TQDZWV+nLlbjc+Nbs0F1SwCOW2Zs46gt3gs3Y6JxKCCajdlYdL7pKNYpHu2HgC0H685eWAJwBmcoQGZbn235yXd58nr3+8Sbtqe1btOSyik3Kf4VQpYpiOJD'
'~$b64_logo_turuncu += 'M8WoCl/k4iymw4gjssetSfjc5z7H7/3e77Jo8SJarRbVapVfeNMv8tY3vpV6vUbuY9hFiYSLAHMh2Y96Vcm8YkzQRmxqEHbe31Ruf8Jy/PnCXffC/fshL1smnGXKi7a8CR5D9LxEQvFvFkOiJRGawEdvG2P5OsO3tzSR1OLVMAWBEUlRnyVkhFBlruBVxRGyPoVvq4Tw3FQz4/Wvfz3HHX8crVaLJAmD/n99/OOU0yppmgbPJw7G3juMwETLcOminCsXZbSzIJk18x4X4UoFQQ0uLX/rUPWY9370fdUl5z/3rGWnnPZb1trEqzqMwfqg6F+QFp0P10VN6DYeB3bvQW08fxTyOB6Y6OFAdzfu/6+9N4+zq6j2xb+rqvY+U4/pzCEDhBAJhCmgyBUD'
'~$b64_logo_turuncu += 'P6+IXpGfaKKIok+QAHJFxate5dEdhyeiwhNkCiKgyNW00xVUFJXJgAgJBEHmJIRM3Um6T/eZ966q9f6o2qdPOgMdJnmfd758Dt05fc7eVfvsU6vWWt/1XY4NWQ9fe4/f+u+9d1YgIciwqetoIXm/ELCe1u5CgyYxUjYIw5Z0JrNP0VbaAWxhZvrJT34ybubMmXPDMBjHbI2PI0AIsUNdWVIcb+G+8fl8/rlqNR46/NgDq3+//umZEw855OAwDFustdpFal03des9t6SbuZeyJsMGm/v6nuxIpYYxskDu8EVPwpY333xz+sADD5yXClMpY03MicFIvqp+bESuUCe5jv3b+h81RBv3lN977LHHcjLMzOho75jvD1HfaDAASLfZsMZCkGQLCxIkCkMl'
'~$b64_logo_turuncu += 's/7ZTY/A1YxxXeiXB213NwTQmSzao4Liu91VS7jswX0E4m5m6+WkxoSxkixeEYzkvN6CkbY+YxUq9mHFTunLA0K4kCywa/bk6Hklz6/jng65bNOg6O7etYHoafjZQ52Keijino6D4DYfe1OU/jQStZQxNlNNwD0dYnSftp56UGaQewDuafzjWPKJPMj+ddZvFJLyil2G+Ec9lxize3bXnT2BAoClWGoBpvs1rXyrOPOvYJ4y8vwOJ7KK1I2G7XsASxYWbN0uW7AAJ19Ov6A5PT3rVNcBZLNteH79RvzqV7/GWUvOBMgRLhYvXoSrr7oWDz34ANKprJePSKjilGxqXctZJ4IEtkDoqHKIoYDQ4HdPC+jbBO55QmNACJAVqLLgmnVMTc2inq0WIEiw'
'~$b64_logo_turuncu += 'p/cRxRAgCax4oQZrDFIpAdIEK4g8/Z+T0GTEoCTnZj3BxNUBot6rWEqJqFbDzOmz8JnzPolapQJtDFKpFtz557tw9133oKUlhzjWrrDe54tcl2sLE1l8fLZBIBi12NSrT4T/JJzZAXmipoqZNkbjJtwNDAG9O4Z6+LHHwlt+8u2pb19y0ecyudY51phYSimttbA8+oZyXhox13NBQoj67l3Uf+45CvNif6+PTbN1ehpUH7QjnbjP2sK6jQ4zMWCDIFC5bHZ2X3//eGZ+zg04njRxwoQ3KBUExhhNflckks8ESX2Z5/daJmsttvZv2ShTqeLjj/cFYS49o729/XAiGrE3BIA8XcaOhIWJiEmQLJfLxf7+/jXjp0+v7EqeCyNfzpSUcnIulzssiZ8m'
'~$b64_logo_turuncu += 'Rh5Ivr0E5+0SCIKJIMul0lDfhk0rW1tbt+8qv5cYvG3btk3JteXm5XK5A6y11jrGKqRnf1oAMNbnVi2Y2UohValQWbPh6S2P9M77ZWkxufAT99RJDNPhaowa/MydfjYuPEnY6Gn4vMjeLqSvMaxfGN/u/703ntCfR73nYP8w2HV4cnfHnuWYnrvXx1y64++RL2n4DoBWjL17NwNYQT358l7KcyHpObe7KSwd9XPsGDke93SeChfi3d31Gw3lX/tbYM8eaX3HsgiLRS9gCOIGAOctwIJgJVY2irq6eE2l/fciPfwYSB0Mq2MCScOo75QlXKsXR5TwfcSYwCQgSSKXbsX13/8hPvzhD1EqnYIxmlOpFD73+c/hfaecgsC4ZU4IUfcqkvwWMUODGhhs'
'~$b64_logo_turuncu += 'Lj8nrIAUwDNDhEfvtMikBALlJLSM97yccfLhKp9hMESQ7LYQCoKYLaSSkIFEVVvXuoQFNAMRE8WWWTMj9jk348NolhLvINmFC4RBiFKxiAsv/DKmzpqJ4fwQlBKwRuOSSy5BqVJEGLoSFoJ3YIgQEKFUAw7psnjfPhpR5L23JIbII+P3U7EygLIU/Knty89tbQxPun0C0609H2p708nnvLdz0j4nGWNjYkijDQAmCKq3TQEA6XUnybWpYYDEunXP/6VUGO4XrgYkBpEVRJZYsiW/qDPDWEvSda+Gy58K9q4nu4ihBSxIW5sZHh7umDJ58kHT9tlnIjNb9rSS5G6TALS/LNZdVLBnQ+ZaWiZbG3UBkI888kiGbDixvb19NnvPRwjAGmfcUDdY9dgp'
'~$b64_logo_turuncu += 'CwFRLpcrW/sHNrW3txfWrVvX0ZZrm5XLZmdba1kQkU3uPTYQyUAA176GmAUJlEuljVu3bn3hiCOOqLhD7/glSzzau+66S3V2ds7IprP7Jer9DLcJAuA0M5ndtQcTEVkhBBUKxTUbNm9+ZnfH9+eg2267rXPSpMlzw1TYwcxGAAQSdQZpskk0BEhB0Npdi4Gtg6s/P/E/NuK4waT+jbkbwofuDgcwCWOjzgMjxm7lS1lIX0s0aGzuBzfPxrDi7pB4Qs9iJO+UzPkoOPbnWKXMfOweZ3JPxzp/vIRmTxghZTSSbgQcmeNsOPWSPXUzb9yAJCHEP41hXDvAk42Yezpmw8kIJ3vQZIyy4fjJGJOxU8NPHvVIEMDJwH2m4XW7m09jNFHBlWg8AOy5YL1u'
'~$b64_logo_turuncu += '4HrRawGgZgd/kVJd70ml5kxAZeWmxvkCkBvw18o+9uCbBMlvM2t2HCI/l3pfYqc8UqefkPdsLCGXzWHlQ6vwg+t/hPM+tQS1ShVxLcbJ7zkJ7znp/8evb/0FOlrGeaFctwNlGmFkuvBYfVPJbAHtJAXd1U0DVQYqWsBSQk9xbEvjl9FkrTNMrsA2UadAoifJMCRhrGMTGnZqJ4ZdXZRTwfAF18mqnGQ1GJBKYmh4GMcdvxAf/djp0FojTKeQTqfx37/6NX7/h98jFaZdH736qu5Cu677OeNLB0doC4FKbB25xA1rp1gRAMEsYFXqF6NLQgjgx3p7cl1zjzpkytxDzhMyEGw1c1LvRhLGGlhhnegzUA/HMbOVUsr169avvO22X12eS+fyulKpGqCm'
'~$b64_logo_turuncu += 'lDIxYggjSErJcVxGjABCCJbWMhFZay0raViLNAUBiwAhImahgEBK2b7+hRdmvemYYz4yfcaMSVprKKVcv0B/LzvWJsEye3onJRUMSGUyncxy/KpVq7r6168PO7o69sm1tk6yli0RkSffAkjEQMjTkwDLGkoqKhQKW/LD+U0zZswxW154dtKM2XNmhqlUBzMbS0kLevabteT76zcw3pEayuefrlar/YceemiiOD46fAgA2Lp1a2bGjBkzM7mMKw/wH50xBgS4svPkFD7UCwCF4cITpVJp24IFC3Z3fGbmoFAotM+bd9AMpRQZY1wyOLkCLq83Auv8uDiKeePa/sfnAcNivhiRPXOq+BZu4fFu5Z5FA3a8HT3t/fWNZKxvxt55QgDwAPXki749TvK3'
'~$b64_logo_turuncu += 'OaNeM5bzM5xo8NVw4VGNEYOUGIrkd4z6fW8avio4tqZTSxkjW9PV5ZHlno6FGCnwbhx/YrxGj7HxbzscchenaTTEjZGCPSFxb25JuqjvaSPVGHNmoFv8FUsHjpan/8HEZiaATUA3wTMtk4MHEW6uBvgMCTWF2RgCSfZKJiPxHfeoxzT8gmFijWw6g4sv/iaf9J53YsqkyajWKiBoXHrZJVi18iHkB4aQSaW84DD7MFrytXfeXNK80YAQA0yWSCRSR0lOyLtGDNeFwPP1HAkGgOcsOlcnYbuRI5ZYBrRl1/XYE0uM9exQamBN1k1oUiclEOsIKpD45sUXIwhDRFEMpSSKxRK6e5wzT0LUDW4Sjg2EwFBMOGF6jPfNsqjGrp4aSIyb+14wwwkhC1gh'
'~$b64_logo_turuncu += 'oLQWTw+Nn/onIL9DeJKZgx/95+LJ71jy9c9mW9unG61dE1MkOakR4lli2IQR0KxZKUVD+cHygw+sWD5r1vSnjzji6GfM88/z9PHj7TO7uZnmzJnDePxx4KCDgMedOAMOOgjPPPMMAUAQBAQAhUKhPUyluph5exRFnHgynrzhbjJqIIX4QVprSQiBTCbdJok6C4VC15Z8PnfIjBmzUmHYzpYNg4X3dkmQU+d3rEUzYrMAbBvYts7aOD9hQltx7Vo9Y9KkCbOCIBBaa8ettaCkQNyxL4ndJsD60LpBf/+2J3K53DCAnej7DZ8BXXrppeERRxyxbxiGwmitSRAlncvBTn9VyJHuBwBkrGMzODj4SGtr6xA8gXVX5QEPPPBARqlUe1trywx/n1D9C+df'
'~$b64_logo_turuncu += '7a6j//5ZAyGFLBXK2194atOaZdH1Veb3NQ7Z+pzSaI3D3S0+iRFUcLm8e5Ih7ub1ryeMrltrRON8G+dSb4/T0Ett0i7eMxYklHmBF28WmVDsGw3KrtA4hiTdfDv15DeNtTyAwdQDgHs6WgBcBmfJGzcBjV7Z6PMyXpww0/jaZP4vZrAJIyLa/QBu4p4OejGDPSqpupQB0DAN/DpDwXj3XA83RFgZWCTXordvHzrkOkD3MCgWEBJkvBXzvhYBjjxOEMleki2sYaSCFDZufgEXXdiNm26+AdrGqNZizJ49G8uuuwanffAjUGEIxLH/0lvnPfmvr/ChpyThL0CQBPYCTO7Ku0HUo1Mmida4gXjlDPh6aapvmSw8kYQBy+QFcL2+JOD63iUeVX3/SiMf'
'~$b64_logo_turuncu += 'OTEqpSK+fcl3sOCoBajVqgAElApx1VXfxerVq9CSa0OsNUZ0El0gTkMiJSy6D9FQUkL7gnA0pF6YGu4OBpMCDFTvpKVPFBvCk8TM6F08MfXG828+ady0me8yxsRSKacGaUxyB3rZSwYZgpCCrbUghmVr1eqHV91WGBxaccgRb3ty2rRpu+qL9JLAzLW1Tz+9vlKpbKjVanE2m1XWJGUGTuwb7AqqE7PuCUtkjOFsJtsWpMLJxWLxMCLicZ3j5gJIg6D9FgBgSqgpdfFmT5enaq3GW/v6nk+nw/7BwUEKhJjQ3t6+H+pnQ/3rlphXdhcFvr2MzA/lCxs3b1wzbdq02m7q3wC4AuxsNju+vb3zDQ0XYGQfSCNsY/JV2EIKEVWiLVv7Nj8xNTW1SA2F'
'~$b64_logo_turuncu += 'BKPR398fjhvXOSnXkptsXPLSvc7fKIn1qXfQI1hBQhSGS2s2rOtff/Rb3uLKG5Z21vMt3NOxP4D5GBuJARgxcI+AB9cwQGNWxf8nwGtsprF7jc1dzTkhojzo/80NrW3advH6sWC0p7MnL2a0Adjl/TbqdwHn7X0PcESVpTu/Z2f0dIqlPXnT09NxPlwIt7EVz+jzjB7LWO4XavhJGNt7kvMKAN+invwW7umQtIf8JbDzRWMA/I/qbetXxr982I9h1GR6GQAFQeYasmqDggoUKasQQHIAaUMoKAgWECwhIEFQAIQTbrCAjg26MhNxy49/ip8v/yWyuRxISFSrVbzzXe/Ehd1fwvZt2yFVAK57SgzjKfkG5IwPJ7k19ylGDETMrvAaQMyM2BJp680v'
'~$b64_logo_turuncu += 'Cc+AdMXZNcNwBBTHrNQQiCwQWS+f0HD8xEBaH+K0cAuwy8O5xUOqAKXSMJacdTYuuOCzqFRKYAZSqRCrVj2Mi7/xLbS1dILIddwTRInMEgQRilWLc/av4phJAtXIQEmMyrv4jYJ7HxNBxkYWo9y4mwBuLO7mu27sSY1767kHTJ9/1LkqCL07YilZ7iQ8sWOkSS1b4wkISqm1a9f+9fHVD98499B9nzjggANqu1nA9xqJ55Fubd1ULlfXxHFcFMJzYokgJSAgOPG8mV3bJRdSFSAiq5TKZFLp2aVSaVY6nT60vaPd1zGx8HbM5YDZPQz7jgIMVkqJSrm8fbB/27PZbHv/xo0buzrHjds3nU7PsDsYCGcohd+A0Mj0GQAVhgtr8/n8xvHjxyf0/Z3m'
'~$b64_logo_turuncu += 'CQDPPvtsap8p++yXTocHJ/k3t4nieh16EpsQViT7M5QKhTVr16zZsP+b9t/lxiKR59qydku6q2v8vHQ63QKC4fpuiADLru03N4gxePRv3rb6oqkX9p/wkUNdfq8nz+jpTNaDRFk/8RjG+tn/iZaSbTjO6w4utAjAFSnPxc4h2N0ZDgGnnPKkf67RgL+c+TYu8mLUv/fkNe8OiWdl4Pbs11NP/v6xem/dXuLM9wD8D/hWnbsY157GuDdjH+u9lTSvvR/A97q7WTjvbc8YS2x9NCywSKwtPdBHUF+RlBKCpZWsWEKxhISEgnC6lpCQI8aOAjhpXWckMiqHz33m81j73Fpk0mkQCJVKmT57wWdx1rmfwJZtfRCCYM0INTsxKs7oEAwEDBEshPsdTtfQ'
'~$b64_logo_turuncu += 'wLWuiZld9tYZK3I/qa5qotnXszEQWfaF24D2JQD1LgE+JGrhzATTSGG3cS1gUCgMYPGiD+KK712OWuTyYUopDAwM4swzl6BYKkJI6XbwSTgXDAGLSmQwpz3GhYcYxJHPYfqYGsgRdkAjzpxltjKAMEL9vP1bm57hbgha6uvrH3ooGFhx1/hDTzr1c9m2zv11rDUAYY1bRC04KfaFgGBJkv2dwEIIVSwWNq/661+/NXVS5+pjjjlxYHfht5eCxBC0t7dvj6Lqplq1NpAYebfQ+1tS1L+oDTxP97owCKRSwT5DQ0OzsrncglwuN5XZV08mIgP+s6p7vAKw7gRUGC48my+Vnps9e/ZQpViZOn7ixHmpVKqNmQ07nnzdC4T/CEDs5Mi8ARrO55/gOO47'
'~$b64_logo_turuncu += '9NBDk8TnDtcnmWffmr7sxCkTD0qn0pOMMZYdw9F98g1KKda4nojWa1IODQ09sXXz5m1z5tT7s42+/gxAlll3dHa2H0zOgNOIFuxITjhx/qRrFiGrlWp13dMbH+7ZcMkgEVnGTpuXPYXudoVEYPbevXzfa46eEQr7v8CFBRvFmHe32Cb34v0NeZ/GDcEw9i7/NlZDsbv3vxgMnDFYC+BCBlPPi7TOAuCK6KmTPLv0MgDtGMl57Wk8u5vHS53jDsPCSGiyAOBs6sm7mtOdnK+dsTsD9yJv7LUAxISYbhQs71GUDiWFRlEAQQELDiA48AZOQXiPjth3HYDrExkGAZ7ftB5nf+KTiKIIQrg8Xi2q0ne/dxnOPOPj2D7UD0hnEF3pt9OjdPk3n4dLiq/r'
'~$b64_logo_turuncu += 'RougraPy11VH/N8NSbIkCUJAKgkIQdoyaYt6AXfy0PAhSjTUtyXj8PEeZoZSCkPDAzjppJNx400/8Ow4AlhACYVzzz0PDz/8IHKZjJPlAtcXdGavfAKDS4+IMS5gp1VJO94VSSRUkAuXEUFERlYrQfulAKP3H0gWTbr5wg9mDv3El9/dMXXf92utNcDCWk+YsEnYTkJ6BiXgGtNatjDG8JP/ePy6zZs3P3zyqWdsBvCKGbdGTJ06NS6XywOx1v3+KQb8Qg+zUxTf5TfdByCkoEw205Yf2J6b0NU1JQxDBYzIaRHDlTkwEhaQ9wKd1z04OPCUUqqvWq2GpGj8lElT9nc1c6gvZQSCItc5gMGOymmYGZA6jit9fVufzLalholoJ/HjZMjMLPNxvr2r'
'~$b64_logo_turuncu += 'q2u+ClS9Vr4ehm34cJ2CD4NAZIzhbQPbVlWJCkS0qwWGAODWW28Nx49vm9Caa5ntnnRUK9dsF1RvjeP/00ZDKknF4fKGJx5+9tnpcyYO+fclx7Xc09GJkdDdWNmTEsAWJOLDY9hZ/7OwB6HiF1t8Cbs34H8bw/vHeo6X83dgxBhEAM6hnvx2dLsYxBjemwhUfxTACdg9+eblGKy9hcZIB4MzqCf/6O6a1+4KL9W1ZqAbK7EyTnHmMwrpkkQoFEJWcF6aM2rSqXOwY+wJCBCEM3ZwuoMd2XH4w52/x6fO/TSCMPQKGBImNnTd96/Cxz9+JoaKAxBSeA1HQUyCmImYRV3kWDNDW0cmScKLBgRtgZplVCyjHGv0Dw9iW2EQA4U8DQ4PUaVSBcjVx2nr'
'~$b64_logo_turuncu += 'H+zCm6ZufPy2nYQ3buyJC47qXSgO4b3vPQU/+ektCMPQhf0IyGQzuPCii/DTn96CllwralEN1hrfesbdbwERqhFw3gEW755iUI4YQsGJosi6TQdJMCV1ywyjJGRk5c3jLu9/lLshFntyyTOXfyqc8PYT95124FHnqCBUAJgSjntDODX59I20gCuINkop2bdlyx9W/OnO2445/vg+b9heaePGADB9+vTq8PDw1lKpvBHJ6JhhLcOahrCd90jqXh4AgNDS0po2xojJkye3wz/X+HVzpgJOaIUBIQSDSERRVNq2ffvazs7O7flqFWEYtre0evks4c2PY6iwJVfsLkgw4MYmhRTlcnnzhk0b1nZ2Th7a00Tvv//+MJvNtiXtd5LZEwFCSiQq1omvDguW'
'~$b64_logo_turuncu += 'Uopytdy/bt36x0488cRdsicTrF27Vs2aNWtmNpeZZLSrr0mC0BK+DKFhGfJmGtv6Btb+Z8eX+47edyT86anzDBe2m4W9l+da7TsrizEupq85GJy0x2nHiMbmi82RMcJEvLvhuUZDvhxOvivEngkWr+Z1sRgJ4xUAnEY9+d9zT4ccK7EEPYOWezpmAvg6dl2T9loZNQDeh3Fe9gCAU6gn3zvW+STYGwNH3ehueP1SCyyST8b3rgo4/FpIWQVWRlgJwZIb82/11jreeyNv6AgSsMC43CRce/116P7yUkqlUnUlhzjSuP7663DBBZ/HUHEYsTYQKvA5MIIlV2nH5PJxTmXEGykQjM+txYZRi2NAEN79zn/D+09ZhPed8n588NQP4o1HHw1jLODzc0wC'
'~$b64_logo_turuncu += 'ieRWQjbRzP74LkxoXSwIxhoUS8M468yz8F//dQvCIIAxGsZopFJpXHHFVfj617+KXDYHa9jv1L1xZCAQhIJRePNEg/91qEEUs2tWBO8p+ihZvcmAd0YEQURabpUi91UeueGYmcVvLroic9Qp5348zLXNN8ZUXdmBF4GxzMnDwrI1ThXfWquVUkGxWFh/9x13XL7fzJlrjzzyyDK/+jfzULlcXA+AmNm68jO2bqyW2Vr21dPsi6sTg2vTmbRMZdKqa/z4LFxJo23QTWF4oq273MxGGyulRK1a7du+vX/d9M7OzZvXrm0bN27chFQ61WWtjaV0DQi818QA2MCNgUdCJTY/NLh227Zt6w844IBBALuSzyIAWLVqlZwxY8bEbDY71RhjBUnnW/qKQGa2'
'~$b64_logo_turuncu += 'lp02jPcEDQA7NDj07BMPP/HCcccdt7vFkpmZ1q1bpyZPnjonTGUkW2hjDazVDFh4mdVkLhYMSyBrjEX/xq1/BzAw/4Pzk+7gDbFhHAq3Y46Ta7CHR7IIASPezWu1AO41errrY5sDYBqwQ3ugXc0tMRoMVyi93hFxnCwUgdjnrDYD+JR/fWLkTMMxRh93T9fzxa5346Ox04KCMwarAPwr9eR/tje1iD0jXt5XAEx+kWuzp7GPHuPePBpb5yTtlu4AsJB68re9lNrKvTFwvBRL7Y5GrtcAi+RB0fhvkaWfKU6lGEoTpPPYKICiwIUpWfmwpXsouOclAgijMDE3FRf/r+/gm9+4FKlUCtY61cK4VsO3v/1N3PyjH6KtvQ2DQ3lI5RqE+oy8q3vyjEdH'
'~$b64_logo_turuncu += 'BiFyZBR2VHy20EYjTIW48qor0fvz5fjZz3vx41t+jHPOOwfVagSlwvqq6PJTVO80kEiNWU84CFSAYmkYYahwzdXX4NrrroUKlAs3GotUKo1rr70O53/608hl20GNVYF+KRREKLPEtLTBD4/WyCkaoazVV+iGi588T7AqgIxIfjO7bHA9FrncGxGhp6cHJ9/6i0Pbp80+QwgiIWVGSBEopZQMlFJhIIMwkCpQUkghhZTCI6xVa6XHHl196QvPP//oSR/60ABQr21+xZHk9CZPnjzw9BNP3JPP5zcEQZCSUioZjIxVBYGUSrqxCvdQSikAoqUll91vv9ntra2t7QACIUQo3Z+lCnZ+kKAAgCgUhlZv355/qrN1epzP5+WsGTNmp9PptJQyAEQgpVRC'
'~$b64_logo_turuncu += 'COXPJ6QUQiop/XFDACKfzz/MXNvYkB/baYpEhNtvv93uv9/++6XT6alSSiGkUFJJIZUSApBKKRkEgVRKSamkVKFyYxwqPPTA6gfy2IM3cNddkG1tbWp817hDhQCpUIbJsYQfOAAphJBSyuQ6hLVqLdry/MBDAIacbR3ZIPmfx/jnkn5rCiNFvaMfCq43GOALiRtCgK87NOTfjgaQgZvD7uao/CNp3+O8t1EEmqVLyXoj9xMA7wbwsH9PY886Neqxp+u5N4/k+AKuWPxTAN5KPfkH98YYJCE/7uk4Ga4NjoX7XMc6btnw972dw67mY+CKuD8C4B3Uk3/spQoHjEF7zfUHOC176ZQA4eFLy+f9djmWy8VY7E/Wa3sBzItPWCJDsx+AI2KOapIRABIW'
'~$b64_logo_turuncu += 'Bk7syMJAu/yZzztIkPeWLNgCnblO7vnSVxBXq7hw6ZdgjEEca9haFR/68KlYcNQROP+8z+IPf7wDrZlWZNIpaK1hWJPvXebyeEDSy6we0gJcnmO4MAytNSqVClpbW1Eul2CQtM7hHbZQycacySlAkJCoViJEcQlvf/sJuOSbF+Owww9HHEd1g5vOZPDd716Oz372AmTTOQgir1Thx0EMKRw5JjQGNx9dw/6dhErNQgrnfpABkQtP+oG4n8wwoUBYjcVfB9snXsXdGwSWjrC5enqW8oZ7e6u10vBDLGTOumZ3iokEW9ed1rMfhPDqvgRCpVp+6qlHV9/8wAN/uf+UN/3LVr/rf9WQeDwf+9jHhr/+9a8/uGLFivMXLDj8Q9lMy34MG4AhmFm6yKJz'
'~$b64_logo_turuncu += 'XYUQbIyBNa6Oa2Bg25+nTJ4SVyrlCVprZsvKbQJcLx4hBMF1umbDbJitrFWrG1avfPiK9vb2px585sGCrFa3BEFqdaVSOVBrzcysCBDMrBgQvlM2EZElIq2UosHBwXv/vuqRH8+fv2BjQ35sl4t6JpPR+eH8c8PDhZXMNumbJcnfLL7bAVtrmQhGSmWH88N3r1754LXnnnuu3tPncNxxsLffnqnVqrW7y+XKLK1jMLPyhFwXj7QMa5mYrXCF8iJ64bktNz/68HN/m3jqL8tOkB7sxWqN7zG2D1yvNVffsrN6RTLfxLsJAKzBS9Q5fI2RfE5zAWwAUMKOaiGJlz6i6OceDC/PtStZqKTrNfXkf8c9HX8E8G8A/hWuG8MEjDQHBXZ8c7LcYBd/a0Rj'
'~$b64_logo_turuncu += 'OUEMV65QglNVWQ2njfk36snHQMKE3DN9PoHrDtDJ3NORBfBBOJZoEhpsVCXBqLE2LpXJuRoL1EfPpdHTo4ZjRH4uZThSzMMA7qWe/CPJ+fZmPqMxpsQog3HSlJ7MvgMH/8Bq3HylWXRbN+5US3G8ZyB1C2CpPTQ46aCIK3daRONAmkEkLAyM86Vg/cOwdsLEZMBsnYETDAgLIsb20lac/pGP4IorL0OutQXVahVEQCqVRhRF+P51N+Cyb38Xa9atQS6dgQwUrDWOQOFTMSOsPIDB0DpGS0sLVqz4C94w70BUKhVkMhn84Ac34IwzzkRbawe0jpEUJSV3uxQuaR/FMSqVIqbvMxNf+vIXceYZZ0BIQq1ahRCSUuk0A8CX/vNL+MbF30AmnYMQCk4x'
'~$b64_logo_turuncu += 'fySnRI4kgWLMuPmNVZy2P6MSGQSioU6P4FrnKJfoo4Qr4I4QRyK9MHdd5cFG5iQAMIN6F++TNuPnjZcd01pLJMMw2xpqkZIUShIiJFZKUBiSMYKkCDQLG617+un+thY5+C8nfbRy5JFH7s4reVXAzOKSSy7J9fX1dcyaNWscgJRkVjIllbBCyZQUQoRso4gMGas1IITVlUq8tbOzU9RqpSygAq11YIUgpTVEGJKUEpIlW2FZa22stRwVi4NTZmbWL158XhEAli9fLjdufLw1lWofh0hkY6IgdPppQRzHyU7dkjFWhKEOgdrfn9rQN/vEY/Pnv+tdL1oXyMx0ec/lremu9FQItMc6DiigQEoppJR1TyCOLYehjBBFhTP6v7T+d523FN91/rsivIgH'
'~$b64_logo_turuncu += 'vXw5y3vv7cnNnj19Rki2xTIrY9yiRGRI1yBsZEhrA6OV1aXK8EXjvr6+d96ywcWLF0ejj8c9HQGAjobzNoagCDtLLyWLnKaefPHFrsfrBZ5I0yjQ27iAJ+EyYMTAaerJF8Zw3J28DK8duScD14hGwzDa8CUPDWcUqrs4l0TPoH0pOVDPnGzBSHlBo+HfgeuG3YdVGzdBouG5xvmONup62abB2pJltNO648dkX44I95ji5d3oFkux1J6J5Yd1yXG35qnvfdfq0/62o5FbJIFec4g86RSm6GeGIsMwZNmSIQMmC4Z25o61M2pkwGRg4boOsHD/FlJga3Erjj36GHz/xmswZ+4cRFEEZoaUEkopbN68BcuuuQ433HgDnl+/FgIBspkshCRoo2Eb4nvC'
'~$b64_logo_turuncu += 'N93MtWRw33334YAD5tQN3LXLrsPZS85CS64dxhgIISGkgBQSzIxSuQita5g5YxY+cvpHcM7ZSzB12jREtZo3iEA224K+vj4sOesc/Pevf4lMOofE0pL/aX2jVimAYsS4+JAavnCwRTViKMkuyZaQKJLbSYBJOK8PDBMECMtafjX3A3PRrlriuE+U8NhPLwrb0CafqFoRDmdoKF2i9rYcDw2nafx4YBsAbAPa26ocVdt42hFHxAcffPBOC95rCWaWvb33h8AGCQBhGBIAFAqF+j3a1QVEUSsDQHt7e2Xr1q0chmE2eV0qlSIAaGlpcR/+dve+qDXiKIp43rx5kZ9n/ctKRHjqqadSa9euVUNDQ5SctxFRFHF7ezu3Dg3ZNy9aVNsbD5eI8Jvf/CYl'
'~$b64_logo_turuncu += 'pVSVSkUUCgUql8uETqATnSiVSpTL5bilpYW11vqkk06q7s3xmZnuuuuu1NatUOHwEBVSBcIAnAjUgHtNrequmSkLc1bPSZVXgxXbhEPSLw0AXm0tTm8A6h71a9qN4VVAMp8eHrR7am67NxhzQngRlsteLDafk7/9ahod579Aj51wkz7rr8vBcrGvJl+Ihepu3K0XqFMusKL27YirsWUtLCwZxGBygUpLGpadNwdhnZwSsTOC5Dw6qQSGCnlMmNiFr3/rq/jw6R8CAERRDGZGKhUCADZt2ohf/upXuOXHP8HDqx5Bpeo2klIGSAUpqCAAATDGIpNNYcV9KzBnzv4ol0rI5nK4+pprce45ZyOTzrmwprWItAbYoq2tHfMOOhAfWLwIixYtwrRp0/wY'
'~$b64_logo_turuncu += 'nLENggBCCNx+++/x6fM/g6eefsKplMTO5ieC0cllFgQUq4wvzovwjUNjVCJAKTjZLWpgN7pcG1gmja3JhJLDihZ/6+PpC2fNej7CUveSl/Xp74jdhtpeA/wzz91EA3ZREzcmvF6Zk7vCS5njS53fS72eL4qezle8vdCrNtYXw6swlwR7MSGmboA2Y0l6sjhzpRThlI3pv75nWfHsexo9uUVYJHvRaxYEJ/cY6O6Yq9o6HqK0jQYOxhu2xKgZ18rDZ+ssLKQUqEYVlOMiPvCB9+N/Lv0SDpg7FwBQrVagtUYmnYFUCnEcY9WqVfjtb3+LO/7wB6xZuxbbtw2AGWhv6wCBoAKBe1fcgzlz5owYuKuvxbnnno1UKoMoqmHixImYP/9gHPuWY/GOE0/A'
'~$b64_logo_turuncu += 'EYcvQBAG0NpA6xhCCCilIITA888/j4sv/iZuuP5GEBEymQyiOHalAOzp5kC9mWWpxvjiQTG+MT9GTbscH0lyBg4jhbluOwbX9hrESjBZUKEksgvHXV96dHRo8hX4fF9Pi9PejnlvvpR7mudYjvNyrtPr4fgv9xxNNPF/FfbKYneDxVKQvUDeetx4PuCPWlXzW4J/vP/K0ql37crIHaXe96mYqpdqRMJwrAGWlgwMGTBrGHJ9sJkMLGsfrnSenGVnBIUUEIIwXBzCxAkTcOY5H8MZZ/8PTJ4yBQBQq1XBDCgpoQIneF0uDmPzlj6sWbMWa9auxf++7HJs3rwF2WwG99x7N/bffzaq1SrS6TSWLbsOS5acBSUVLrroInz0Yx/DlCmTEfhjaa0RRy56'
'~$b64_logo_turuncu += 'l8k6nkA+n8d1112H7373e9i4cQM62zoAIsRxXK/VSuq2FDmVlEps8e1DIlxwMKNaM6j3uyMGCdQVN5gdzcGSJ5wQTCBFWNTytI4fxbfsNjTZRBNNNNHEDtirQu+lILscLL9jTrqrIDd8M6vbuybEc3/xmfSvPrgUx+tuX+zW68sHHtQ/vzygcJFCdjigXCARasUhlA0gEUJx6MoEWEGQAkHVi8EJElKoul5iR1snSsUSer7yNbzlzcfja1/5Bp577jmkUmmk02mACKViAcXhPKQKMHvf/fD2E07AkiVL0NHRgXKpskO7mXohsRAQFEKIAPPnz8eMGdNRrlRRLBRRLpdhrUUmm0Umm8WWLVtw1ZVXY+Fbj8fnP/8FDGwbQGfHOFdaYExDIbI7figI'
'~$b64_logo_turuncu += 'VZawlnHjmyJcMJ9RjYyrdSMgaeTKBJAkZk8q9XxHCIJOBwiLhr7TNG5NNNFEE3uHvVYyWQzYbrDYOPWerw7LF/6Ujjs62+3sH38ufccXl4IsQLwIyyXQaxZioXow+uUvc5x9d8DpFwJkQ4lQSwQs2amdSFa+Vs7VxRFLL+klAEv1guc4doSOztZObN7Yh4u6e7DwX/4VZ55xFn77m99heGgYuZZWtLR1IJXOQFuLUqmEYrGAWq2K2NQQRTV3nAYQEZQMoVSAcrnkDFoqREtrC7LZLLTW+MuKFTj//E/jLccsxL+fdz6eevJptLeNg5QCUS12bXSSrgAAwAxFjHwETJAxfn1sBR+do1GtaUjBXinD5d6EcLXqDIz0zWOAmHQqQKpsxO+eTZv/5G6I'
'~$b64_logo_turuncu += '0Z26m2iiiSaa2D3GUAc3GsRAN930/NLqF9rfcGZQarknjNqndcrZ3/iCum/eSn3jv/di8ZAPWZqFWKju1v/1lzemFi2UJrxOUfC2GoqGmY1kSCZ25Uo0UvaVyGA15nWZXT8vqy3SYRq5TBbDgwVc/4MbcNONP8TcuXNx3PELcfzxx+HwBYdjn2nTkMvl/JABwMJYDa3rjWLcn2hEWaWltRVCCPRv7cffH3sc995zN/70xz/jkdWPIIoiZFOtaG9vh9YaUVRz7x3F9BD+fMNV4PhJMa4/soZ9Wy3KFSCQyam5bgudkLKfM/lmQwydFkhFRjwxrDMfO/LGUszdToZy7z+vJppooon/N/GSWTNJsfcXU78/oVVPuY1NxijKpiti6+rN9Pg5y/Rp9wOO'
'~$b64_logo_turuncu += 'fdmPK+lu3K0XoTt8IXjqwhjV/9SIVGyrMYiJYQSThqYYhjQMa5en83LKFhpMGtYTUBgWSV8TIZxRqNWqiHQEKSQmTOzCfvvti7lvmIu5B87F1Vddg3Xr1qK1rQ33rfgL5h00b4c6uCVnnoe2jla89dhjYKzF6tWPYsPGF2CtY0OmgjSCMKwLQdlEiT9Rbheun5wioKgZcWzx6bkxLp4fIQVGiYGgIc8GL+BLcK1i4Qu8QYBlMinBYQT5/ICR75z6o+iJvSCVNNFEE0004fGyaKFJicAXU7ed2xHPvlLboCxEmNViqDpMmy65p/WH3/nbwI+HAeAsnBUswzINgI9Nffj/q3L5Ygt9lOYIhuPIIhaGYrJkKEbsVE/gauMsGzBiGETeyLmmqiTgCsVp'
'~$b64_logo_turuncu += 'pD6O2aJaq6JarSKGI4e0ZFphrEU6E+C++1bgDQfORaVUQiaXwzXXLsM5Z5+NrnGTUCoUwZYRpEIIAbBX2TfWurCpSDw2Xwzu69ykcAIhQ1VgajbGtw6O8KFZGnHsmqMKMRJ65OSNyQcgkwpwgAGdkpSKGU9XOTi57aboyeWLIBc3825NNNFEE3uNlxCiHMFikFkOlotrdNUXw9+n2/XM77ClquSc6BIHXPS24lnvOzx13BWbW269Zdn2ZQUG0zvxqdTttSv+fCL+/djh1JbTAXxSUXBoxDWARI3YCCYIInKemtPC9yofiSqMM2oj6iAW1hhE1tTl9lOZEFmR8WoiAIyGlApCjBgnwLEkAYaOI6QzKThLY2GMBduRLtMQzv2q92gTTjY6EEAxdh0I'
'~$b64_logo_turuncu += 'TntDhK/tX8WslEW15gyfIAYEnJRw3TQ6/y3pKUAuz6jTklIR05MVG7y744e155qkkiaaaKKJl46X3Xk3MXIXR++4tBr0nUOqEhJioW1UatFTD5pij7hmZuHDf1mSvfx0AonbcUUNALXiWH1frfe6KdHkY1KkPpVCuDaFbCqgMJAIreLAKFYsk84ELB3jkuRIaNAL75GQSAwig+uGSFuD2MRgNj6B1ZDTq3tR7jljDWpRhCiOoI1h6ySBAVC983ZDV2cocqHKfJlxQJfBz98b4+Y3VrEPWZQj16/TsSSJrQWIuN76JjkvEXzLZYrThFRk8Y+yDt7VNG5NNNFEEy8fL8uDS9DgyV3Tnf7DQIqnXC84aLGIKoHOifF04CHDSN90XvaGM4jiKwdb7vnN'
'~$b64_logo_turuncu += 'zX2LSwBwG5aVUcMV78p+tHdAbz+VIE4llgssCRG7MGXErpGNYBYkWBILBjH7WjPrJK4EQBCemCIgyHURcBqV2oUZJUMbZzO8krpvTpqIMzsdUPaNM11jUQG2tl6wLQmILaNQAibkDC5caPDJN1q0D1mUN1uQcrk4L7fFzIk+gLO6JHy1QqLSxohTktM1Qw8Vwe8d/+PahqZxa6KJJpp4+XhFDBzQYOSqtPx/pu/py8SdPw1telJM1aqAjFv1NJCht2pZfOu4obf9/azMkb/U4bZfFYa+9mgvYH5bvmkLgMs+io9e/aTsPzaW0elE9G+C0WlYQlMMBlu4HlogWMdhZIKrjSZAJLVlFpatN2Kui7U2EWJNiCKnkVuXwahT+22d6cHeeCYWSAhCIAVi'
'~$b64_logo_turuncu += 'wyhUgZYA+MQRBp9/s8b+XQb6eaA6ZKFCn2sj4h2Ufeq/eh6k8+YsLCEVcroa04p+k1488yeVTU3j1kQTTTTxyuAVM3CAM3LduFMtrb717guD/35bmifdFHD7giqrWiis7KAJ0ZA2iEHz0yo9v1oNP9+e+ubKj6F8V6wG76SWF/5+U99N/TC4AwZ3vHnSmydWi3R8ZMSJzOLNlsW+TDJ0jYm9VyXIJkXTnuZYLzMQJMFsQBAQvvO6Nb7DgE06DTgIkt5AAmwtWQJLcm1yIhYoVQm5wOLUeREuONJiwX4MlC2qzzJkhSEVwESc9OR0pBJnIOslD9bLcDGMJISBAIoRXb2hyF848NeVgmdLNo1bE0000cQrgFdFXDMpIfj3cae1zVbHL2vF1A9s6Z+v'
'~$b64_logo_turuncu += 'LSpWqM1iGP22YAtsAWmFURpl1LCdNcprtSw8HqP8FAX6WalqT2TbCi+0tWysrC/pju1FvKGk7ZE1ow+zwu6vWUzVVmRiZjKsiWFgUG9gXM/JJbk3ywaz5+yPTCYFBiOdSqGvfyvWr3vBNSy1/r3GwLBF1RBgJSa1Mk7eH1hyaIwjpjn7Uxti0FaGiL1R9Or/Iw0vfDeBRLEE7tAMmLSkVI3RXxb0H+Nutj8EgGYpQBNNNNHEK4tXTT060a0kCaz44Nv+o7z5yKXPPPqOzPPb9qsRtsg4WIuaLXGVI46piBoXhUGkDNWgEYOlQZWK0FStGqqWqygVtI3yLEwZwioI3anZTCgbnalwJA3FpBHBcOxnlSiLJGQPwJoYpWrRdTHwCFUarbkciABjGeWY'
'~$b64_logo_turuncu += 'UatoADEOm2hw2oHAKQda7NfpmJO6amGHAPLi1wn9HyCw5MZ/utMnNB6GYQtKBQiqmlYUbPDxiT+NnuZFkOiFbRZxN9FEE028snhV2yOM0CuI//b5zmMy+ZlXFjYddtjfVr093rBpCpcwIGoYhJXbSdMwYq4ipsiysDBkECESMWIRc41qtoIItXrbVMsGGjW2IrKaYtIUQVMEZ+S0a2tMAITPw7HLy4Ec8QTsmqNaCmAQwJBCTgH7t9bwlslVnDgzxrFTgVzGAEyIAFBEwHYGlxnkOzG5rB05qS4JTnJ69QCoo5OYUCAVW7I1i6tLA/yFKXegxAuh6G7oV/MzaKKJJpr4fxWvSf+fOxcuVMfffY8+uf30jotP+c3/7srEH92+aQ7ue/xNtUc3zRCb'
'~$b64_logo_turuncu += 'SxAFlIhQQZYYKohgRQ0xYtRQ4xqqiKERc8Qxa/j/iInJcARNGhGq0FSDoQiWtStdEwCRC1NaWMTWoqY1KnHkDBws2lIKh00OcewsgXfMiHHk1BoyLQKIDWyFERuGsAAPCWCYGRYgwVRX/yeAZGLJEv0vuFQgYEEUpCSoarCqRuILHbeYPwLNkGQTTTTRxKuN16zB3fJFi+Ti3l4DpPHzw459/5FzV355RtfAYcPFDJ7pnxY9sXWGWD88UWzPz8D2fDsG4oiLGESMAhmqAGRgKQJIwwoNjQiWLDRH0BSjxmXESDRQrKuBg4VhhmUDIkZWWXSkY0xviXDQeIOjJjHeOMHgDeMZQZoAFrDCwjijBaEAHgLMFgaqYOcNeqFk77uxZ26SqBduMxhWMMJA'
'~$b64_logo_turuncu += 'AVUjBmPGZSu32MuOvxtF7oZ4FZqVNtFEE000MQqvaQdX7+YQESzALXe89Y1nHbzPU0smdw0fgDQAgbhkWrF9oEus2dqKZ/vS2JRX2FIWGKoFFBmJYk2hbICSraJiIkSoISZn2lSgkQoNUqqGjjBCW8aiK6MxNaNx8HjGnC6DmV2EzhQjlTKANUAZiGrO2sgAEGmCK3YDOA/wkGU2AEsCG8f+J28AIXy3AzczCwErgZQUQC2mQRBu2Rrzd6f/As8AQLMEoIkmmmjitcNrauASLF8EufhnMGDgXHyv5ZxTvvWRKV35T3a1Vg+CqAExNOD6nWoN0haAJGipUIkVShVB5Rioxk6txMIZnNYU0Ja2yAUGOWmg4BS26lDuoYV072ELNgxR8+LHEiADoEBA'
'~$b64_logo_turuncu += 'kcFM4ADM1mcTNdVJkizZtboBW8uAAEKlgMjSWkN0Q5XsD8fdgucBZ9iaRJImmmiiidcW/xQDl5ybF0EkHs1Z6M5++fTvv78tPfyJELW3ZKVBWTOzRRQIhgohhRIEYsAwuexVQ85LwP/PmRFrLLRhaAvncglAhgwZAqQEJAHWWqdxaQCUnMeGCoEsg5wxZOelcZ1M4uUvLYEtQEGgWABARdOzTHTldrY/nNGLAcAbtnngZq6tiSaaaOK1xz/TwAHwYcsGQwew+McHpv7ruOzwh3Op6MSWjJkAAowhJnBsDYMtkzUkwCASDJKU2DBY39IG8AQQkTAd3e8kCUIRrHI2h4uA2Q7wMAADkKr3pmP4pqQswEyw5GrbZECuarzKXGSmv1WZflGE/a8dDNty'
'~$b64_logo_turuncu += 'WKKmx9ZEE0008c/CP93AJUgMneiFSfrHrD5t6j775IbelUnpk6Uyx4TSdgAWiBmxIQPLVjjvjUBEZHnEVarnyer/dD8IgAXbCIRhMBWcB2ddSxtXMucYkK6BgCChJCsvhIIaU8TAQzHTrbG1t3b9HI/X59AMRTbRRBNNvG7wujFwDaDliyAW7RDaIzz/P9r2awurxwtp3i5h36SYZ6VCABJe/wowhi0LGCbXLIAkIBXBCgCGYauAHQYwBCDyZBEFEIGs0yERCiDykU6AEFmOIbDeClqlQSuq0q640+DhpEdbYpibhq2JJppo4vWF16OBq4MZhMUQGGXs7v23ts6ZXaX57RkcHgqzgEKaTRazRYAOJW1qhyZAEYASgCKAClB38XyhNgBAALHrflNi'
'~$b64_logo_turuncu += 'Rp8lrIOhpxn8dy3x8DaBJ2f3YmiHsTXza0000UQTr2u8rg1cI7gbAv8A7c6obP4wJlJrMDkj42kSYpLVyNiibZMFdFCENqEQ+lxaxEAFhDIxiiRRkBJbaow+FuivWfRN6kXxRc7v5FGaaKKJJppo4pUEOwam5G4oXgT5Slvp+vEXQi1fBMn/F20EmmiiiSaacPg/EeZra0JMYMcAAAAASUVORK5CYII='
'~$logolar.turuncu = New-Object Drawing.Bitmap((Akis $b64_logo_turuncu))
'~$merkezResim = New-Object Drawing.Bitmap((Akis $b64_merkez))
'~$sahneResim = New-Object Drawing.Bitmap((Akis $b64_sahne))
'~$amblemResim = New-Object Drawing.Bitmap((Akis $b64_amblem))
'~$uygulamaIkonu = New-Object Drawing.Icon((Akis $b64_ico))
'~
'~$form = New-Object Windows.Forms.Form
'~$form.SuspendLayout()
'~$form.AutoScaleMode = 'None'
'~$form.Text = 'AimPlus'
'~$form.Icon = $uygulamaIkonu
'~$form.Opacity = 0
'~$form.ClientSize = New-Object Drawing.Size(1030, 640)
'~$form.FormBorderStyle = 'FixedSingle'
'~$form.MaximizeBox = $false
'~$form.StartPosition = 'CenterScreen'
'~$form.BackColor = $zemin
'~$form.ForeColor = $koyu
'~$form.Font = New-Object Drawing.Font('Trebuchet MS', 9.5)
'~
'~function Ekle($ana, $tip, $x, $y, $w, $h, $yazi) {
'~  if ($tip -in 'Anahtar', 'Kaydirici', 'SecimKarti', 'AyarTablosu', 'EkranOnizleme', 'LisansKart') { $c = New-Object $tip } else { $c = New-Object "Windows.Forms.$tip" }
'~  $c.SetBounds($x, $y, $w, $h)
'~  $c.Text = Cevir $yazi
'~  $ana.Controls.Add($c)
'~  return $c
'~}
'~function Secili($d, $evet) {
'~  $d.BackColor = if ($evet) { $vurgu } else { $kart }
'~  $d.ForeColor = if ($evet) { [Drawing.Color]::White } else { $koyu }
'~}
'~function Yuvarla($c) {
'~  $cap = [Math]::Max(8, [int]($c.Height / 4))
'~  $yol = New-Object Drawing.Drawing2D.GraphicsPath
'~  $yol.AddArc(0, 0, $cap, $cap, 180, 90)
'~  $yol.AddArc($c.Width - $cap, 0, $cap, $cap, 270, 90)
'~  $yol.AddArc($c.Width - $cap, $c.Height - $cap, $cap, $cap, 0, 90)
'~  $yol.AddArc(0, $c.Height - $cap, $cap, $cap, 90, 90)
'~  $yol.CloseFigure()
'~  $c.Region = New-Object Drawing.Region($yol)
'~}
'~function Kutu($ana, $x, $y, $w, $h) {
'~  $k = New-Object Kart
'~  $k.SetBounds($x, $y, $w, $h); $k.BackColor = $yan
'~  $ana.Controls.Add($k)
'~  return $k
'~}
'~function Dugme($ana, $x, $y, $w, $h, $yazi) {
'~  $d = Ekle $ana 'Button' $x $y $w $h $yazi
'~  $d.FlatStyle = 'Flat'; $d.FlatAppearance.BorderSize = 0; $d.BackColor = $kart; $d.ForeColor = $koyu; $d.Cursor = 'Hand'
'~  $d.add_SizeChanged({ param($snd, $ev) Yuvarla $snd })
'~  Yuvarla $d
'~  return $d
'~}
'~function Yazi($ana, $x, $y, $w, $h, $metin, $boy) {
'~  $e = Ekle $ana 'Label' $x $y $w $h $metin
'~  if ($boy) { $e.Font = New-Object Drawing.Font('Trebuchet MS', $boy, [Drawing.FontStyle]::Bold) } else { $e.ForeColor = $soluk }
'~  return $e
'~}
'~$suruguler = @{}
'~function Surgu($ana, $anahtar, $ad, $min, $max, $x, $y, $w) {
'~  $t = Ekle $ana 'Kaydirici' $x $y $w 28 $ad
'~  $t.Min = $min; $t.Max = $max; $t.Value = [int]$Cfg[$anahtar]; $t.Tag = $anahtar
'~  $t.add_Changed({ param($snd, $ev) $Cfg[$snd.Tag] = $snd.Value })
'~  $suruguler[$anahtar] = $t
'~}
'~function Salter($ana, $x, $y, $w, $yazi) { return (Ekle $ana 'Anahtar' $x $y $w 28 $yazi) }
'~
'~# ---------- Iskelet: sol menu + sayfalar ----------
'~$menu = Ekle $form 'Panel' 0 0 220 640 ''
'~$menu.BackColor = $yan
'~$marka = Ekle $menu 'PictureBox' 10 12 200 56 ''
'~$marka.SizeMode = 'Zoom'; $marka.Image = $logolar[$Cfg.Tema]
'~$oyunAdi = Yazi $menu 14 68 200 20 'Oyun: ROB RUN'
'~$durum = Yazi $menu 16 570 196 56 'Oyun aranıyor...'
'~$gosterge = Ekle $menu 'Panel' 4 94 4 29 ''
'~$gosterge.BackColor = $vurgu
'~
'~$sayfalar = [ordered]@{}
'~$simgeler = @{ Sistem = 0xE946; Boost = 0xE945; Ping = 0xE701; Grafik = 0xE7F4; Renk = 0xE790; Crosshair = 0xE81D; 'Geniş' = 0xE740 }
'~$menuler = @{}
'~$Anim = @{ Sayfa = $null; Ad = 'Boost' }
'~$gecis = New-Object Windows.Forms.Timer
'~$gecis.Interval = 15
'~$gecis.add_Tick({
'~  $p = $Anim.Sayfa
'~  # Hedefler her karede okunur: DPI ölçeklemesinden sonra da doğru kalır
'~  $sol = $menu.Width; $ust = $menuler[$Anim.Ad].Top
'~  $p.Left = $sol + [int][Math]::Truncate(($p.Left - $sol) * 0.68)
'~  $gosterge.Top = $ust + [int][Math]::Truncate(($gosterge.Top - $ust) * 0.68)
'~  if ($p.Left -eq $sol -and $gosterge.Top -eq $ust) { $gecis.Stop() }
'~})
'~function Sayfa-Ac($ad) {
'~  foreach ($k in $sayfalar.Keys) {
'~    $menuler[$k].BackColor = if ($k -eq $ad) { $kart } else { $yan }
'~    $menuler[$k].ForeColor = if ($k -eq $ad) { $koyu } else { $soluk }
'~    if ($k -ne $ad) { $sayfalar[$k].Visible = $false }
'~  }
'~  # DPI ölçeğine göre konumlar düğmelerden alınır
'~  $Anim.Sayfa = $sayfalar[$ad]
'~  $Anim.Ad = $ad
'~  $sayfalar[$ad].Left = $menu.Width + [int]($menu.Width / 5)
'~  $sayfalar[$ad].Visible = $true
'~  $gecis.Start()
'~}
'~$y = 94
'~foreach ($ad in 'Boost', 'Ping', 'Grafik', 'Renk', 'Crosshair', 'Geniş', 'Sistem') {
'~  $pn = New-Object Hareketli
'~  $pn.SetBounds(220, 0, 810, 640); $form.Controls.Add($pn)
'~  $pn.Visible = $false
'~  $sayfalar[$ad] = $pn
'~  $d = Dugme $menu 12 $y 196 29 $ad
'~  if ($ad -eq 'Boost') { $d.Text = 'FPS Boost' }
'~  $d.Font = New-Object Drawing.Font('Trebuchet MS', 10.5, [Drawing.FontStyle]::Bold)
'~  $d.TextAlign = 'MiddleLeft'; $d.Padding = New-Object Windows.Forms.Padding(14, 0, 0, 0)
'~  $d.Tag = $ad
'~  $d.add_Click({ param($snd, $ev) Sayfa-Ac $snd.Tag })
'~  $d.Padding = New-Object Windows.Forms.Padding(42, 0, 0, 0)
'~  $d.add_Paint({ param($snd, $ev)
'~    $f = New-Object Drawing.Font('Segoe MDL2 Assets', 13)
'~    $renk = if ($snd.Tag -eq $Anim.Ad) { $vurgu } else { $soluk }
'~    [Windows.Forms.TextRenderer]::DrawText($ev.Graphics, [string][char]$simgeler[$snd.Tag], $f, (New-Object Drawing.Point([int]($snd.Height / 4), [int]($snd.Height / 4))), $renk)
'~    $f.Dispose() })
'~  $menuler[$ad] = $d
'~  $y += 31
'~}
'~
'~$dilDugme = @{}
'~$bDil = Dugme $menu 12 318 196 26 'Language: TR / EN'
'~$bDil.add_Click({ Dil-Uygula $(if ($Cfg.Dil -eq 'en') { 'tr' } else { 'en' }) })
'~
'~# ---------- Tema seçimi ----------
'~$temaDugme = @{}
'~function Boya($c, $arka, $on) {
'~  if ($c.Tag -isnot [array]) {
'~    $k = $c.BackColor.ToArgb(); if ($arka.ContainsKey($k)) { $c.BackColor = $arka[$k] }
'~    $k = $c.ForeColor.ToArgb(); if ($on.ContainsKey($k)) { $c.ForeColor = $on[$k] }
'~  }
'~  foreach ($alt in $c.Controls) { Boya $alt $arka $on }
'~}
'~function Tema-Uygula($ad) {
'~  $arka = @{}; $on = @{}
'~  foreach ($k in 'zemin','yan','kart','vurgu','soluk','koyu','lacivert') {
'~    $eski = (Get-Variable -Name $k -Scope Script -ValueOnly).ToArgb()
'~    $yeni = Renk-Yap $Temalar[$ad][$k]
'~    if ('zemin','yan','kart','vurgu','lacivert' -contains $k) { $arka[$eski] = $yeni }
'~    if ('soluk','koyu','vurgu' -contains $k) { $on[$eski] = $yeni }
'~    Set-Variable -Name $k -Value $yeni -Scope Script
'~  }
'~  $Cfg.Tema = $ad
'~  [Tema]::Vurgu = $vurgu
'~  [Tema]::Vurgu2 = Renk-Yap $Temalar[$ad].vurgu2
'~  [Tema]::Iz = Renk-Yap $Temalar[$ad].iz
'~  Boya $form $arka $on
'~  $marka.Image = $logolar[$ad]
'~  foreach ($k in $temaDugme.Keys) { Secili $temaDugme[$k] ($k -eq $ad) }
'~  if (Get-Variable -Name lisansKart -Scope Script -ErrorAction SilentlyContinue) { Lisans-Bilgi-Guncelle }
'~  [Api]::KoyuBaslik($form.Handle, ($ad -ne 'beyaz'))
'~  $form.Invalidate($true)
'~}
'~$n = 0
'~foreach ($t in @(@('siyah', 'Siyah'), @('beyaz', 'Beyaz'), @('mor', 'Mor'), @('turuncu', 'Turuncu'))) {
'~  $d = Dugme $menu (12 + ($n % 2) * 100) (348 + [Math]::Floor($n / 2) * 27) 96 24 $t[1]
'~  $d.Font = New-Object Drawing.Font('Trebuchet MS', 7.5, [Drawing.FontStyle]::Bold)
'~  $d.Tag = $t[0]; $temaDugme[$t[0]] = $d
'~  Secili $d ($t[0] -eq $Cfg.Tema)
'~  $d.add_Click({ param($snd, $ev) if ($snd.Tag -ne $Cfg.Tema) { Tema-Uygula $snd.Tag } })
'~  $n++
'~}
'~
'~# ---------- Kurucu kartı ----------
'~function Kurucu-Adi { if ($KurucuAd) { return $KurucuAd } return (Cevir 'Kurucu adı') }
'~function Kurucu-Penceresi {
'~  $p = New-Object Windows.Forms.Form
'~  $p.SuspendLayout()
'~  $p.AutoScaleDimensions = New-Object Drawing.SizeF(96, 96); $p.AutoScaleMode = 'Dpi'
'~  $p.Text = Cevir 'Kurucu'; $p.Icon = $uygulamaIkonu
'~  $p.ClientSize = New-Object Drawing.Size(360, 390)
'~  $p.FormBorderStyle = 'FixedDialog'; $p.MaximizeBox = $false; $p.MinimizeBox = $false
'~  $p.StartPosition = 'CenterParent'; $p.BackColor = $zemin; $p.ForeColor = $koyu; $p.Font = $form.Font
'~  $ag = New-Object Hareketli; $ag.BackColor = $zemin; $ag.SetBounds(0, 0, 360, 390); $p.Controls.Add($ag)
'~  $r = Ekle $ag 'PictureBox' 125 20 110 110 ''
'~  $r.SizeMode = 'Zoom'; $r.Image = $amblemResim
'~  $e = Yazi $ag 20 140 320 34 '' 16; $e.Text = Kurucu-Adi; $e.TextAlign = 'MiddleCenter'
'~  $e = Yazi $ag 24 178 312 26 ''; $e.TextAlign = 'TopCenter'; $e.Text = Cevir "AimPlus'ı geliştiren kişi."
'~  $bD = Dugme $ag 30 222 300 40 'Discord profili'; Secili $bD $true
'~  $bD.add_Click({ Start-Process "https://discord.com/users/$KurucuId" })
'~  $bG = Dugme $ag 30 268 300 40 'GitHub profili'; Secili $bG $true
'~  $bG.add_Click({ Start-Process $KurucuGithub })
'~  $bS = Dugme $ag 30 314 300 36 'Discord sunucusuna katıl'
'~  $bS.add_Click({ Start-Process $DiscordDavet })
'~  $k = Dugme $ag 30 356 300 28 'Kapat'
'~  $k.DialogResult = 'Cancel'; $p.CancelButton = $k
'~  $p.ResumeLayout($false); $p.PerformLayout()
'~  $p.Opacity = 0
'~  $belir = New-Object Windows.Forms.Timer
'~  $belir.Interval = 15
'~  $belir.add_Tick({ $p.Opacity = [Math]::Min(1.0, $p.Opacity + 0.1); if ($p.Opacity -ge 1) { $belir.Stop() } })
'~  $p.add_Shown({ [Api]::KoyuBaslik($p.Handle, ($Cfg.Tema -ne 'beyaz')); $belir.Start() })
'~  $null = $p.ShowDialog($form)
'~  $belir.Dispose(); $p.Dispose()
'~}
'~$kart1 = New-Object KurucuKarti
'~$kart1.SetBounds(12, 402, 196, 74)
'~$kart1.Ust = Cevir 'KURUCU  •  KİM YAPTI?'
'~$kart1.Ad = Kurucu-Adi
'~$kart1.Alt = Cevir 'Tanımak için tıkla'
'~$kart1.add_Click({ Kurucu-Penceresi })
'~$menu.Controls.Add($kart1)
'~$bw = Dugme $menu 12 480 196 28 'Web sitesi'
'~$bw.add_Click({ Start-Process $WebSite })
'~$dc = Dugme $menu 12 512 196 28 'Discord sunucusu'
'~$dc.BackColor = [Drawing.Color]::FromArgb(88, 101, 242); $dc.ForeColor = [Drawing.Color]::White; $dc.Tag = @('discord')
'~$dc.Font = New-Object Drawing.Font('Trebuchet MS', 10, [Drawing.FontStyle]::Bold)
'~$dc.add_Click({ Start-Process $DiscordDavet })
'~$bp = Dugme $menu 12 544 196 22 'Gizlilik politikası'
'~$bp.add_Click({ $null = Politika-Goster $true })
'~
'~# ---------- Boost ----------
'~$sb = $sayfalar.Boost
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 770, 48); $h.Text = Cevir 'Boost'; $h.Alt = Cevir 'Tek tıkla performans ayarları'; $sb.Controls.Add($h)
'~$k1 = Kutu $sb 20 66 770 116
'~$bFps = Dugme $k1 16 16 738 58 'MAKSİMUM BOOST  •  KAPALI'
'~$bFps.Font = New-Object Drawing.Font('Trebuchet MS', 16, [Drawing.FontStyle]::Bold)
'~$sistem = Yazi $k1 18 84 734 22 'Sistem ölçülüyor...'
'~$secenekler = [ordered]@{
'~  BPlan = 'Yüksek performans güç planı'
'~  BOyun = 'Oyuna yüksek öncelik ver'
'~  BArka = 'Arka plan programlarını kıs'
'~  BKayit = 'Xbox kaydı kapalı, Oyun Modu açık'
'~  BEkran = 'Güçlü ekran kartını kullan'
'~  BGorsel = 'Saydamlık efektlerini kapat'
'~  BBildirim = 'Bildirimleri kapat'
'~  BKapat = 'Açık programları kapat (önce kaydet!)'
'~}
'~$i = 0
'~foreach ($k in $secenekler.Keys) {
'~  $kk = Kutu $sb (20 + ($i % 2) * 391) (194 + [Math]::Floor($i / 2) * 56) 379 48
'~  $a = Salter $kk 14 10 355 $secenekler[$k]
'~  $a.Checked = [bool]$Cfg[$k]; $a.Tag = $k
'~  $a.add_Changed({ param($snd, $ev) $Cfg[$snd.Tag] = $snd.Checked })
'~  $i++
'~}
'~$k3 = Kutu $sb 20 428 770 130
'~$bTemp = Dugme $k3 16 16 738 42 'Eski geçici dosyaları temizle'
'~$tempYazi = Yazi $k3 18 68 734 24 '2 günden eski TEMP dosyaları silinir. Kullanımdakilere dokunulmaz.'
'~$null = Yazi $k3 18 96 734 24 'Boost açıkken oyunu yeniden başlatırsan Xbox kaydı ayarı da etkili olur.'
'~function Temp-Sil($yol) {
'~  foreach ($o in Get-ChildItem -LiteralPath $yol -Force -ErrorAction SilentlyContinue) {
'~    # bağlantı (junction) klasörlerine girilmez
'~    if ($o.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
'~    if ($o.PSIsContainer) { Temp-Sil $o.FullName }
'~    elseif ($o.LastWriteTime -lt (Get-Date).AddDays(-2)) {
'~      try { $boy = $o.Length; Remove-Item -LiteralPath $o.FullName -Force -ErrorAction Stop; $St.Silinen += $boy } catch { }
'~    }
'~  }
'~}
'~$bTemp.add_Click({
'~  if ([Windows.Forms.MessageBox]::Show((Cevir '2 günden eski geçici dosyalar kalıcı olarak silinecek. Devam edilsin mi?'), 'AimPlus', 'YesNo') -ne 'Yes') { return }
'~  $St.Silinen = 0
'~  Temp-Sil ([IO.Path]::GetTempPath())
'~  $tempYazi.Text = (Cevir 'Temizlendi: {0} MB') -f [Math]::Round($St.Silinen / 1MB, 1)
'~})
'~
'~# ---------- Ping ----------
'~$sp = $sayfalar.Ping
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 770, 48); $h.Text = 'Ping'; $h.Alt = Cevir 'Bağlantı testi ve güvenli ağ ayarları'; $sp.Controls.Add($h)
'~$p1 = Kutu $sp 20 66 770 230
'~$bPing = Dugme $p1 16 16 738 44 'Ping testini başlat'
'~Secili $bPing $true
'~$pingYazi = Yazi $p1 18 74 734 140 'Kayıp, ortalama ve dalgalanma (jitter) ölçülür. Sonuç oyun sunucusunun pingi değildir.'
'~$p2 = Kutu $sp 20 308 770 170
'~$bDns = Dugme $p2 16 16 361 42 'DNS önbelleğini temizle'
'~$bAg = Dugme $p2 393 16 361 42 'İnternet kullanan programları kapat'
'~$bDo = Dugme $p2 16 66 361 42 'İndirme paylaşımı ayarı'
'~$bWu = Dugme $p2 393 66 361 42 'Windows Update ayarı'
'~$agYazi = Yazi $p2 18 118 734 44 'Kablo kullan, indirmeleri durdur. Yazılım mesafeden kaynaklanan pingi düşüremez.'
'~$bDns.add_Click({ ipconfig /flushdns | Out-Null; $agYazi.Text = Cevir 'DNS önbelleği temizlendi.' })
'~$bDo.add_Click({ Start-Process 'ms-settings:delivery-optimization' })
'~$bWu.add_Click({ Start-Process 'ms-settings:windowsupdate' })
'~$bAg.add_Click({
'~  if ([Windows.Forms.MessageBox]::Show((Cevir 'Tarayıcılar, Teams, Spotify, Epic ve OneDrive kapatılacak. Kaydettin mi?'), 'AimPlus', 'YesNo') -ne 'Yes') { return }
'~  foreach ($p in Get-Process -Name $kapatilacak -ErrorAction SilentlyContinue) { $null = $p.CloseMainWindow() }
'~  $od = Get-Process -Name OneDrive -ErrorAction SilentlyContinue | Select-Object -First 1
'~  if ($od -and $od.Path) { Start-Process $od.Path -ArgumentList '/shutdown' }
'~  $agYazi.Text = Cevir 'Kapatma isteği gönderildi.'
'~})
'~
'~# ---------- Grafik ----------
'~$sg = $sayfalar.Grafik
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 770, 48); $h.Text = Cevir 'Grafik'; $h.Alt = Cevir 'Hazır kalite seviyeleri'; $sg.Controls.Add($h)
'~$null = Yazi $sg 20 60 770 30 (Cevir 'Tek tıkla oyunun grafik ayarlarını düşürür. Görüntü net kalır, dokular silinmez.')
'~# Yalnizca grafik ayarlari, oyunun kendi ayar dosyasina yazilir
'~$adlar = [ordered]@{
'~  resolution_setting = 'Çözünürlük'; render_scale_setting = 'Render ölçeği'; cast_shadow_setting = 'Gölgeler'
'~  anti_aliasing_mode_id_setting = 'Kenar yumuşatma'; global_texture_mipmap_limit = 'Doku küçültme'; anisotropic_filtering = 'Doku filtresi'
'~  lod_bias_setting = 'Detay mesafesi'; settings_grass = 'Çim'; settings_water = 'Su'
'~  additional_lights_setting = 'Ek ışıklar'; additional_cast_lights_setting = 'Ek ışık gölgesi'; depth_of_field = 'Alan derinliği'
'~  hbao_setting = 'HBAO'; screen_space_reflections_setting = 'Yansımalar'; auto_exposure_setting = 'Otomatik pozlama'; motion_blur_setting = 'Hareket bulanıklığı'
'~}
'~function Seviye($lod, $cim, $isik) {
'~  return [ordered]@{
'~    render_scale_setting = '1'; cast_shadow_setting = '"disabled"'; lod_bias_setting = $lod
'~    settings_grass = "`"$cim`""; settings_water = '"low"'
'~    additional_lights_setting = $isik; additional_cast_lights_setting = 'false'
'~    depth_of_field = 'false'; hbao_setting = 'false'; screen_space_reflections_setting = 'false'
'~    auto_exposure_setting = 'false'; motion_blur_setting = 'false'
'~  }
'~}
'~$seviyeler = [ordered]@{
'~  'Kapalı' = $null
'~  'Patates' = (Seviye '0.4' 'low' 'false')
'~  'Düşük' = (Seviye '0.8' 'low' 'false')
'~  'Orta' = (Seviye '0.9' 'low' 'true')
'~  'Yüksek' = (Seviye '1' 'medium' 'true')
'~}
'~$seviyeDugme = @{}
'~$seviyeler['Patates'].render_scale_setting = '0.6'
'~$seviyeler['Patates'].global_texture_mipmap_limit = '2'
'~$seviyeler['Patates'].anisotropic_filtering = '0'
'~$seviyeler['Patates'].anti_aliasing_mode_id_setting = '0'
'~# bu anahtarlar yalnızca dosyadaki değer sayıysa değiştirilir
'~$sadeceSayi = 'global_texture_mipmap_limit', 'anisotropic_filtering', 'anti_aliasing_mode_id_setting'
'~$tablo = Kutu $sg 20 202 770 230
'~$liste = Ekle $tablo 'AyarTablosu' 14 8 742 214 ''
'~function Seviye-Sec($ad) {
'~  $St.Seviye = $ad
'~  foreach ($k in $seviyeDugme.Keys) { Secili $seviyeDugme[$k] ($k -eq $ad) }
'~  if ($ad -eq 'Kapalı') { $liste.Text = if ($Cfg.Dil -eq 'en') { $EN['kendi'] } else { "Kendi ayarların.`n`nUygula'ya basınca panelden önceki grafik ayarların geri gelir." }; return }
'~  $v = $seviyeler[$ad]
'~  $satir = foreach ($k in $v.Keys) {
'~    $d = "$($v[$k])".Trim('"')
'~    if ($d -eq 'false' -or $d -eq 'disabled') { $d = 'Kapalı' } elseif ($d -eq 'true') { $d = 'Açık' }
'~    $d = Cevir $d
'~    '{0}|{1}' -f (Cevir $adlar[$k]), $d
'~  }
'~  $liste.Text = $satir -join "`n"
'~}
'~$kalite = @{ 'Kapalı' = @('Senin ayarın', 4); 'Patates' = @('En yüksek FPS', 0); 'Düşük' = @('Yüksek FPS', 1); 'Orta' = @('Dengeli', 2); 'Yüksek' = @('Net görüntü', 3) }
'~$x = 20
'~foreach ($ad in $seviyeler.Keys) {
'~  $d = Ekle $sg 'SecimKarti' $x 92 146 100 $ad
'~  $d.Text = Cevir $ad; $d.Alt = Cevir $kalite[$ad][0]; $d.Cubuk = $kalite[$ad][1]
'~  Secili $d $false
'~  $seviyeDugme[$ad] = $d
'~  $d.Tag = $ad
'~  $d.add_Click({ param($snd, $ev) Seviye-Sec $snd.Tag })
'~  $x += 156
'~}
'~Seviye-Sec 'Kapalı'
'~$gk2 = Kutu $sg 20 444 770 64
'~$bUygula = Dugme $gk2 16 10 560 44 'Uygula'
'~$bNormal = Dugme $gk2 588 10 166 44 'Normale dön'
'~Secili $bUygula $true
'~$gDurum = Yazi $sg 20 528 770 56 'Oyunu kapat, seviye seç, Uygula. İlk seferde kendi ayarların otomatik yedeklenir.'
'~
'~function Boost-Durum($acik) {
'~  if ([bool]$St.Boost -eq $acik) { return }
'~  $St.Boost = $acik
'~  if ($acik) { Boost-Ac; $bFps.Text = Cevir 'MAKSİMUM BOOST  •  AÇIK' }
'~  else { Boost-Kapat; $bFps.Text = Cevir 'MAKSİMUM BOOST  •  KAPALI' }
'~  Secili $bFps $acik
'~}
'~function Ayar-Degeri($metin, $anahtar) {
'~  $m = [regex]::Match($metin, '"' + $anahtar + '":("[^"]*"|[^,}]+)')
'~  if ($m.Success) { return $m.Groups[1].Value }
'~  return $null
'~}
'~function Grafik-Uygula {
'~  try {
'~    if (Oyun-Bul) { $gDurum.Text = Cevir 'Önce oyunu kapat.'; return }
'~    $kok = Join-Path $env:USERPROFILE 'AppData\LocalLow\Kefir\ROB RUN'
'~    $dosyalar = @(Get-ChildItem -LiteralPath $kok -Recurse -Filter 'settings_steam_*.dat' -ErrorAction SilentlyContinue)
'~    if (-not $dosyalar.Count) { $gDurum.Text = Cevir 'Ayar dosyası bulunamadı. Oyunu bir kez açıp kapat.'; return }
'~    $utf8 = New-Object Text.UTF8Encoding($false)
'~    foreach ($f in $dosyalar) {
'~      $yedek = Join-Path $dir ($f.Name + '.kendi')
'~      if (-not (Test-Path -LiteralPath $yedek)) {
'~        if ($St.Seviye -eq 'Kapalı') { $gDurum.Text = Cevir 'Panel henüz bir şey değiştirmedi.'; continue }
'~        Copy-Item -LiteralPath $f.FullName -Destination $yedek -ErrorAction Stop
'~      }
'~      $asil = [IO.File]::ReadAllText($yedek)
'~      $metin = [IO.File]::ReadAllText($f.FullName)
'~      foreach ($k in $adlar.Keys) {
'~        # Once kendi degerine don, sonra secilen seviyeyi yaz
'~        if ($k -eq 'resolution_setting' -and (Test-Path -LiteralPath $genisDosya)) { continue }
'~        $deger = Ayar-Degeri $asil $k
'~        if ($St.Seviye -ne 'Kapalı' -and $seviyeler[$St.Seviye].Contains($k) -and ($sadeceSayi -notcontains $k -or $deger -match '^-?\d+(\.\d+)?$')) { $deger = $seviyeler[$St.Seviye][$k] }
'~        if ($null -ne $deger -and $null -ne (Ayar-Degeri $metin $k)) {
'~          $metin = [regex]::Replace($metin, '("' + $k + '":)("[^"]*"|[^,}]+)', ('${1}' + $deger))
'~        }
'~      }
'~      [IO.File]::WriteAllText($f.FullName, $metin, $utf8)
'~      $gDurum.Text = (Cevir "{0} uygulandı. Şimdi oyunu Steam'den başlat.") -f (Cevir $St.Seviye)
'~    }
'~  } catch { $gDurum.Text = (Cevir 'Uygulanamadı: {0}') -f "$_" }
'~}
'~$bUygula.add_Click({
'~  if (Oyun-Bul) { $gDurum.Text = Cevir 'Önce oyunu kapat.'; return }
'~  Grafik-Uygula
'~  if ($St.Seviye -eq 'Patates') { Boost-Durum $true }
'~})
'~$bNormal.add_Click({
'~  if (Oyun-Bul) { $gDurum.Text = Cevir 'Önce oyunu kapat.'; return }
'~  Seviye-Sec 'Kapalı'
'~  Grafik-Uygula
'~  Boost-Durum $false
'~})
'~
'~# ---------- Renk ----------
'~$sr = $sayfalar.Renk
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 330, 48); $h.Text = Cevir 'Renk'; $h.Alt = Cevir 'Oyun fotoğrafında canlı önizleme'; $sr.Controls.Add($h)
'~$renkAcik = Salter $sr 370 20 200 'Oyunda uygula'
'~$renkOnizle = Salter $sr 590 20 200 'Şimdi önizle'
'~$anahtarlar = 'Parlaklik', 'Kontrast', 'Doygunluk', 'Ton', 'Kirmizi', 'Yesil', 'Mavi', 'Karanlik', 'Gamma', 'Ayrim'
'~$hazir = [ordered]@{
'~  'Normal' = 0, 100, 100, 0, 100, 100, 100, 0, 100, 0
'~  'Canlı' = 3, 108, 160, 0, 102, 102, 106, 15, 100, 10
'~  'Ultra Canlı' = 4, 115, 215, 0, 104, 102, 108, 20, 100, 20
'~  'Görseldeki' = 2, 110, 185, 0, 110, 98, 108, 30, 100, 70
'~  'Neon' = 0, 120, 230, -8, 105, 100, 115, 20, 95, 30
'~  'Günbatımı' = 2, 108, 150, -6, 115, 100, 88, 10, 100, 30
'~  'Buz' = 3, 105, 135, 6, 90, 102, 118, 10, 100, 0
'~  'Sinema' = -2, 118, 90, 0, 104, 100, 96, 0, 95, 55
'~  'Gece Görüşü' = 6, 100, 120, 0, 100, 105, 105, 85, 120, 0
'~  'Siyah Beyaz' = 0, 115, 0, 0, 100, 100, 100, 10, 100, 0
'~}
'~function Renk-Hazir($ad) { $v = $hazir[$ad]; for ($i = 0; $i -lt 10; $i++) { $suruguler[$anahtarlar[$i]].Value = $v[$i] } }
'~$kp = Kutu $sr 20 62 770 100
'~$i = 0
'~foreach ($ad in $hazir.Keys) {
'~  $d = Dugme $kp (12 + ($i % 5) * 150) (10 + [Math]::Floor($i / 5) * 44) 146 36 $ad
'~  $d.Tag = $ad
'~  $d.add_Click({ param($snd, $ev) Renk-Hazir $snd.Tag; $renkAcik.Checked = $true })
'~  $i++
'~}
'~$tanim = @(
'~  @('Parlaklik', 'Parlaklık', -30, 30), @('Kontrast', 'Kontrast', 60, 150), @('Doygunluk', 'Canlılık', 0, 260), @('Ton', 'Renk döndürme', -180, 180),
'~  @('Kirmizi', 'Kırmızı', 60, 140), @('Yesil', 'Yeşil', 60, 140), @('Mavi', 'Mavi', 60, 140),
'~  @('Karanlik', 'Dark boost', 0, 100), @('Gamma', 'Gamma', 70, 140), @('Ayrim', 'Turuncu / mavi', 0, 100))
'~$renkKutu = Ekle $sr 'PictureBox' 20 170 770 244 ''
'~$renkKutu.SizeMode = 'Zoom'
'~$i = 0
'~$sutun = (Kutu $sr 20 422 379 202), (Kutu $sr 411 422 379 202)
'~foreach ($t in $tanim) { Surgu $sutun[[Math]::Floor($i / 5)] $t[0] $t[1] $t[2] $t[3] 12 (10 + ($i % 5) * 37) 355; $i++ }
'~
'~# ---------- Crosshair ----------
'~$sn = $sayfalar.Crosshair
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 370, 48); $h.Text = Cevir 'Crosshair'; $h.Alt = Cevir 'Gerçek boyutta önizleme'; $sn.Controls.Add($h)
'~$nAcik = Salter $sn 420 20 180 'Oyunda göster'
'~$nOnizle = Salter $sn 620 20 180 'Ekranda önizle'
'~$sekiller = 'Artı', 'T', 'X', 'Daire', 'Nokta', 'Kare', 'Üçgen', 'Ok', 'Artı + Daire'
'~$mavi = Argb 0 210 255; $kirmizi = Argb 255 60 70; $beyaz = Argb 255 255 255; $siyah = Argb 0 0 0; $yesil = Argb 60 255 90; $sari = Argb 255 230 0; $mor = Argb 190 90 255; $pembe = Argb 255 70 190; $turuncu = Argb 255 140 20
'~# Sekil, Renk, PariltiRenk, Boyut, Kalinlik, Bosluk, Parilti, Kenar, Nokta, Aci
'~$ozel = @(
'~  @(0, $mavi, $mavi, 8, 2, 0, 8, 0, 0, 0), @(0, $kirmizi, $kirmizi, 9, 2, 3, 8, 0, 0, 0), @(0, $siyah, $beyaz, 8, 2, 0, 6, 0, 0, 0), @(0, $yesil, $yesil, 9, 2, 4, 0, 1, 1, 0),
'~  @(4, $kirmizi, $kirmizi, 6, 2, 0, 5, 1, 3, 0), @(3, $mavi, $mavi, 10, 2, 0, 4, 0, 2, 0), @(8, $beyaz, $mor, 10, 2, 4, 6, 0, 0, 0), @(2, $sari, $turuncu, 10, 2, 4, 5, 1, 0, 0),
'~  @(1, $yesil, $yesil, 10, 2, 3, 3, 1, 1, 0), @(7, $pembe, $pembe, 9, 3, 0, 7, 0, 0, 0), @(5, $mor, $mor, 8, 2, 0, 6, 0, 2, 45), @(6, $turuncu, $sari, 10, 2, 0, 5, 1, 2, 0))
'~$alan = 'Sekil', 'Renk', 'PariltiRenk', 'Boyut', 'Kalinlik', 'Bosluk', 'Parilti', 'Kenar', 'Nokta', 'Aci'
'~$kitaplik = Kutu $sn 20 62 370 292
'~$kitaplik.BackColor = $lacivert
'~$baslik = Ekle $kitaplik 'Label' 14 10 300 22 'HAZIR CROSSHAIRLER'
'~$baslik.ForeColor = [Drawing.Color]::White
'~for ($i = 0; $i -lt $ozel.Count; $i++) {
'~  $v = $ozel[$i]
'~  $d = Dugme $kitaplik (12 + ($i % 4) * 88) (40 + [Math]::Floor($i / 4) * 84) 82 76 ''
'~  $d.BackColor = $lacivert
'~  $d.Image = [Nisan]::Render(60, $v[0], $v[1], $v[2], $v[3], $v[4], $v[5], $v[6], $v[7], $v[8], $v[9])
'~  $d.Tag = $i
'~  $d.add_Click({ param($snd, $ev)
'~    $v = $ozel[$snd.Tag]
'~    for ($j = 0; $j -lt $alan.Count; $j++) {
'~      if ($suruguler.ContainsKey($alan[$j])) { $suruguler[$alan[$j]].Value = $v[$j] } else { $Cfg[$alan[$j]] = $v[$j] }
'~    }
'~    $sekil.SelectedIndex = $v[0]
'~    $nAcik.Checked = $true })
'~}
'~$kutu = Ekle $sn 'PictureBox' 410 62 380 170 ''
'~$kutu.SizeMode = 'CenterImage'
'~Yuvarla $kutu
'~$ks = Kutu $sn 410 242 380 382
'~$y = 8
'~foreach ($t in @(@('Boyut', 'Boyut', 3, 60), @('Kalinlik', 'Kalınlık', 1, 10), @('Bosluk', 'Merkez boşluğu', 0, 30), @('Nokta', 'Orta nokta', 0, 12), @('Parilti', 'Neon parıltı', 0, 20),
'~    @('Kenar', 'Siyah kenarlık', 0, 4), @('Aci', 'Döndür', 0, 90), @('Opaklik', 'Opaklık', 20, 100), @('KaydirX', 'Sağa / sola', -100, 100), @('KaydirY', 'Aşağı / yukarı', -100, 100))) {
'~  Surgu $ks $t[0] $t[1] $t[2] $t[3] 12 $y 356; $y += 37
'~}
'~$kr = Kutu $sn 20 364 370 260
'~$null = Yazi $kr 14 16 60 24 'Şekil'
'~$sekil = Ekle $kr 'ComboBox' 84 12 272 26 ''
'~$sekil.DropDownStyle = 'DropDownList'; $sekil.FlatStyle = 'Flat'; $sekil.BackColor = $kart; $sekil.ForeColor = $koyu
'~$sekil.Items.AddRange(@($sekiller | ForEach-Object { Cevir $_ }))
'~$sekil.SelectedIndex = [Math]::Max(0, [Math]::Min($sekiller.Count - 1, [int]$Cfg.Sekil))
'~$sekil.add_SelectedIndexChanged({ $Cfg.Sekil = $sekil.SelectedIndex })
'~$renkListe = $mavi, $kirmizi, $yesil, $sari, $turuncu, $pembe, $mor, $beyaz, $siyah
'~function Renk-Sirasi($anahtar, $ad, $yy) {
'~  $null = Yazi $kr 14 $yy 200 22 $ad
'~  $xx = 14
'~  foreach ($c in $renkListe) {
'~    $d = Dugme $kr $xx ($yy + 24) 27 27 ''
'~    $d.BackColor = [Drawing.Color]::FromArgb($c); $d.Tag = @($anahtar, $c)
'~    $daire = New-Object Drawing.Drawing2D.GraphicsPath
'~    $daire.AddEllipse(0, 0, $d.Width, $d.Height)
'~    $d.Region = New-Object Drawing.Region($daire)
'~    $d.add_Click({ param($snd, $ev) $Cfg[$snd.Tag[0]] = $snd.Tag[1] })
'~    $xx += 31
'~  }
'~  $d = Dugme $kr $xx ($yy + 24) 62 27 'Palet'
'~  $d.Tag = $anahtar
'~  $d.add_Click({ param($snd, $ev)
'~    $pencere = New-Object Windows.Forms.ColorDialog
'~    $pencere.FullOpen = $true
'~    if ($pencere.ShowDialog() -eq 'OK') { $Cfg[$snd.Tag] = $pencere.Color.ToArgb() } })
'~}
'~Renk-Sirasi 'Renk' 'Çizgi rengi' 52
'~Renk-Sirasi 'PariltiRenk' 'Parıltı rengi' 120
'~$kodYazi = Yazi $kr 14 176 342 36 'ROB RUN dış araçlara ban verebilir. Kullanmak senin riskin.'
'~
'~# ---------- Crosshair kodu: yalnızca sayılar okunur, hiçbir şey çalıştırılmaz ----------
'~$kodAlan = 'Sekil', 'Renk', 'PariltiRenk', 'Boyut', 'Kalinlik', 'Bosluk', 'Parilti', 'Kenar', 'Nokta', 'Aci', 'Opaklik'
'~$sinir = @{ Sekil = 0, 8; Boyut = 3, 60; Kalinlik = 1, 10; Bosluk = 0, 30; Parilti = 0, 20; Kenar = 0, 4; Nokta = 0, 12; Aci = 0, 90; Opaklik = 20, 100 }
'~function Kod-Uret {
'~  $parca = foreach ($k in $kodAlan) {
'~    if ($k -like '*Renk') { '{0:X6}' -f ([int]$Cfg[$k] -band 0xFFFFFF) } else { [string][int]$Cfg[$k] }
'~  }
'~  return 'AP1-' + ($parca -join '-')
'~}
'~function Kod-Coz($kod) {
'~  $p = "$kod".Trim().ToUpperInvariant().Split('-')
'~  if ($p.Count -ne $kodAlan.Count + 1 -or $p[0] -ne 'AP1') { return $null }
'~  $v = @{}
'~  for ($i = 0; $i -lt $kodAlan.Count; $i++) {
'~    $k = $kodAlan[$i]; $s = $p[$i + 1]
'~    if ($k -like '*Renk') {
'~      if ($s -notmatch '^[0-9A-F]{6}$') { return $null }
'~      $v[$k] = Argb ([Convert]::ToInt32($s.Substring(0, 2), 16)) ([Convert]::ToInt32($s.Substring(2, 2), 16)) ([Convert]::ToInt32($s.Substring(4, 2), 16))
'~    } else {
'~      if ($s -notmatch '^[0-9]{1,3}$') { return $null }
'~      $n = [int]$s
'~      if ($n -lt $sinir[$k][0] -or $n -gt $sinir[$k][1]) { return $null }
'~      $v[$k] = $n
'~    }
'~  }
'~  return $v
'~}
'~function Kod-Uygula($v) {
'~  foreach ($k in $kodAlan) {
'~    $Cfg[$k] = $v[$k]
'~    if ($suruguler.ContainsKey($k)) { $suruguler[$k].Value = $v[$k] }
'~  }
'~  $sekil.SelectedIndex = $v.Sekil
'~}
'~$bKod = Dugme $kr 14 216 112 32 'Kodu kopyala'
'~$bYukle = Dugme $kr 130 216 112 32 'Kod yükle'
'~$bOnceki = Dugme $kr 246 216 110 32 'Öncekine dön'
'~$bKod.add_Click({
'~  try { [Windows.Forms.Clipboard]::SetText((Kod-Uret)); $kodYazi.Text = Cevir 'Kod kopyalandı. Discord''a yapıştırabilirsin.' }
'~  catch { $kodYazi.Text = Cevir 'Panoya erişilemedi, tekrar dene.' }
'~})
'~$bYukle.add_Click({
'~  $pano = ''
'~  try { $pano = [Windows.Forms.Clipboard]::GetText() } catch { }
'~  $v = Kod-Coz $pano
'~  if ($null -eq $v) { $kodYazi.Text = Cevir 'Geçersiz kod. Önce AP1 ile başlayan kodu kopyala.'; return }
'~  $St.OncekiKod = Kod-Uret
'~  Kod-Uygula $v
'~  $kodYazi.Text = Cevir 'Crosshair yüklendi.'
'~})
'~$bOnceki.add_Click({
'~  if (-not $St.OncekiKod) { $kodYazi.Text = Cevir 'Henüz kod yüklemedin.'; return }
'~  $simdiki = Kod-Uret
'~  Kod-Uygula (Kod-Coz $St.OncekiKod)
'~  $St.OncekiKod = $simdiki
'~  $kodYazi.Text = Cevir 'Önceki crosshair geri geldi.'
'~})
'~
'~# ---------- Genis (stretched) goruntu ----------
'~$genisDosya = Join-Path $dir 'genis.txt'
'~function Oyun-Ayarlari {
'~  $kok = Join-Path $env:USERPROFILE 'AppData\LocalLow\Kefir\ROB RUN'
'~  return @(Get-ChildItem -LiteralPath $kok -Recurse -Filter 'settings_steam_*.dat' -ErrorAction SilentlyContinue)
'~}
'~function Oyun-Cozunurluk($dosya, $deger) {
'~  $metin = [IO.File]::ReadAllText($dosya)
'~  $metin = [regex]::Replace($metin, '("resolution_setting":)"[^"]*"', ('${1}' + $deger))
'~  [IO.File]::WriteAllText($dosya, $metin, (New-Object Text.UTF8Encoding($false)))
'~}
'~function Genis-Geri {
'~  if (-not (Test-Path -LiteralPath $genisDosya)) { return }
'~  [Ekran]::Reset()
'~  if (Oyun-Bul) { return }
'~  foreach ($satir in Get-Content -LiteralPath $genisDosya -Encoding UTF8) {
'~    $p = $satir.Split('|')
'~    if ($p.Count -eq 2 -and (Test-Path -LiteralPath $p[0])) { Oyun-Cozunurluk $p[0] $p[1] }
'~  }
'~  Remove-Item -LiteralPath $genisDosya
'~}
'~function Genis-Ac($w, $h) {
'~  if (-not [Ekran]::Set($w, $h)) { $gnDurum.Text = (Cevir 'Bu çözünürlük ekranında tanımlı değil. Önce ekran kartı panelinden özel çözünürlük olarak ekle.') + " (kod $([Ekran]::LastCode))"; return $false }
'~  if (-not (Test-Path -LiteralPath $genisDosya)) {
'~    $yedek = @(foreach ($f in Oyun-Ayarlari) {
'~      $eski = Ayar-Degeri ([IO.File]::ReadAllText($f.FullName)) 'resolution_setting'
'~      if ($eski) { "$($f.FullName)|$eski" }
'~    })
'~    Set-Content -LiteralPath $genisDosya -Value $yedek -Encoding UTF8
'~  }
'~  if (Oyun-Bul) { $gnDurum.Text = (Cevir 'Açık: {0}x{1}. Oyun açık: oyun menüsünden aynı çözünürlüğü seç.') -f $w, $h }
'~  else {
'~    foreach ($f in Oyun-Ayarlari) { Oyun-Cozunurluk $f.FullName "`"${w}x${h}`"" }
'~    $gnDurum.Text = (Cevir 'Açık: {0}x{1}. Şimdi oyunu Steam''den başlat.') -f $w, $h
'~  }
'~  return $true
'~}
'~
'~$sw = $sayfalar['Geniş']
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 770, 48); $h.Text = Cevir 'Geniş ekran'; $h.Alt = Cevir 'Stretched çözünürlük'; $sw.Controls.Add($h)
'~$null = Yazi $sw 20 60 770 24 'Görüntü monitörü doldurur, her şey yana doğru genişler.'
'~$ekranOn = Ekle $sw 'EkranOnizleme' 20 90 770 244 ''
'~$ekranOn.BackColor = $yan
'~$mon = [Windows.Forms.Screen]::PrimaryScreen.Bounds
'~$ekranOn.Monitor = [single]($mon.Width / $mon.Height)
'~function Onizleme-Guncelle {
'~  if (-not $St.Genis) { return }
'~  $p = $St.Genis.Split('x')
'~  $ekranOn.Oran = [single]([double]$p[0] / [double]$p[1])
'~  $ekranOn.Sol = Cevir 'NORMAL'
'~  $ekranOn.Sag = (Cevir 'GENİŞ GÖRÜNTÜ') + "  $($St.Genis)"
'~  $ekranOn.Invalidate()
'~}
'~$gk = Kutu $sw 20 342 770 48
'~$genisAc = Salter $gk 16 10 500 'Geniş görüntü AÇIK / KAPALI'
'~$St.Genis = $null
'~$genisDugme = @{}
'~$oranlar = @{ '1680x1050' = '16:10'; '1600x1024' = '25:16'; '1600x1080' = '40:27'; '1440x1080' = '4:3'; '1280x960' = '4:3'; '1280x1024' = '5:4'; '1280x1080' = '32:27'; '1024x768' = '4:3' }
'~$x = 20; $y = 400
'~foreach ($coz in '1680x1050', '1600x1024', '1600x1080', '1440x1080', '1280x960', '1280x1024', '1280x1080', '1024x768') {
'~  $p = $coz.Split('x')
'~  if (-not [Ekran]::Supported([int]$p[0], [int]$p[1])) { continue }
'~  $d = Ekle $sw 'SecimKarti' $x $y 186 56 $coz
'~  $d.Text = $coz; $d.Alt = $oranlar[$coz]; $d.Tag = $coz; $genisDugme[$coz] = $d
'~  Secili $d $false
'~  if (-not $St.Genis) { $St.Genis = $coz; Secili $d $true }
'~  $d.add_Click({ param($snd, $ev)
'~    $St.Genis = $snd.Tag
'~    foreach ($k in $genisDugme.Keys) { Secili $genisDugme[$k] ($k -eq $St.Genis) }
'~    Onizleme-Guncelle
'~    if ($genisAc.Checked) { $p = $St.Genis.Split('x'); $null = Genis-Ac ([int]$p[0]) ([int]$p[1]) } })
'~  $x += 195
'~  if ($x -gt 700) { $x = 20; $y += 64 }
'~}
'~Onizleme-Guncelle
'~$gnDurum = Yazi $sw 20 530 770 36 'Kapalı. Normal görüntü.'
'~$null = Yazi $sw 20 570 770 48 'Yanlarda siyah şerit görürsen ekran kartı ayarlarında ölçeklemeyi ''Tam ekran'' ve ''GPU'' yap (NVIDIA / AMD / Intel paneli).'
'~$genisAc.add_Changed({
'~  try {
'~    if ($genisAc.Checked) {
'~      if (-not $St.Genis) { $genisAc.Checked = $false; return }
'~      $p = $St.Genis.Split('x')
'~      if (-not (Genis-Ac ([int]$p[0]) ([int]$p[1]))) { $genisAc.Checked = $false }
'~    } else {
'~      Genis-Geri
'~      $gnDurum.Text = Cevir 'Kapalı. Normal görüntü.'
'~    }
'~  } catch { $gnDurum.Text = "$_" }
'~})
'~
'~# ---------- Islevler ----------
'~$arkaPlan = 'chrome', 'msedge', 'firefox', 'opera', 'brave', 'OneDrive', 'Dropbox', 'GoogleDriveFS', 'Teams', 'ms-teams', 'Spotify', 'steamwebhelper', 'EpicGamesLauncher', 'PhoneExperienceHost'
'~$kapatilacak = 'chrome', 'msedge', 'firefox', 'opera', 'brave', 'Teams', 'ms-teams', 'Spotify', 'EpicGamesLauncher'
'~
'~function Oyun-Bul {
'~  foreach ($p in Get-Process) {
'~    if ($p.Id -eq $PID -or $p.MainWindowHandle -eq 0) { continue }
'~    if ($p.MainWindowTitle -match '^\s*ROB ?RUN\s*$' -or $p.ProcessName -match '^rob[ _-]?run') { return $p }
'~  }
'~  return $null
'~}
'~function Oncelik($p, $yeni) {
'~  try {
'~    $eski = "$($p.PriorityClass)"
'~    if (-not $eski -or $eski -eq $yeni) { return }
'~    $p.PriorityClass = $yeni
'~    if (-not $St.Degisen.ContainsKey($p.Id)) { $St.Degisen[$p.Id] = @($p.ProcessName, $eski) }
'~  } catch { }
'~}
'~function Boost-Uygula {
'~  if ($Cfg.BArka) { foreach ($p in Get-Process -Name $arkaPlan -ErrorAction SilentlyContinue) { Oncelik $p 'BelowNormal' } }
'~  if ($Cfg.BOyun -and $St.Oyun) { Oncelik $St.Oyun 'High' }
'~}
'~function Boost-Kapat {
'~  foreach ($id in @($St.Degisen.Keys)) {
'~    try { $p = Get-Process -Id $id -ErrorAction Stop; if ($p.ProcessName -eq $St.Degisen[$id][0]) { $p.PriorityClass = $St.Degisen[$id][1] } } catch { }
'~  }
'~  $St.Degisen = @{}
'~  Plan-Geri
'~  Reg-Geri
'~}
'~function Boost-Ac {
'~  if ($Cfg.BKapat) {
'~    $cevap = [Windows.Forms.MessageBox]::Show((Cevir 'Tarayıcılar, Teams, Spotify ve Epic kapatılacak. Devam edilsin mi?'), 'Boost', 'YesNo')
'~    if ($cevap -eq 'Yes') { foreach ($p in Get-Process -Name $kapatilacak -ErrorAction SilentlyContinue) { $null = $p.CloseMainWindow() } }
'~  }
'~  if ($Cfg.BPlan) {
'~    if ("$(powercfg /getactivescheme)" -match '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}') { Set-Content $planDosya $Matches[0] }
'~    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null | Out-Null
'~  }
'~  $hedef = @()
'~  if ($Cfg.BKayit) {
'~    $hedef += ,@('HKCU:\System\GameConfigStore', 'GameDVR_Enabled', 0, 'DWord')
'~    $hedef += ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR', 'AppCaptureEnabled', 0, 'DWord')
'~    $hedef += ,@('HKCU:\Software\Microsoft\GameBar', 'AutoGameModeEnabled', 1, 'DWord')
'~  }
'~  if ($Cfg.BGorsel) { $hedef += ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize', 'EnableTransparency', 0, 'DWord') }
'~  if ($Cfg.BBildirim) { $hedef += ,@('HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications', 'ToastEnabled', 0, 'DWord') }
'~  if ($Cfg.BEkran -and $St.Oyun -and $St.Oyun.Path) { $hedef += ,@('HKCU:\Software\Microsoft\DirectX\UserGpuPreferences', $St.Oyun.Path, 'GpuPreference=2;', 'String') }
'~  if ($hedef.Count) {
'~    $yedek = foreach ($h in $hedef) {
'~      if (-not (Test-Path $h[0])) { New-Item -Path $h[0] -Force | Out-Null }
'~      @{ Yol = $h[0]; Ad = $h[1]; Tur = $h[3]; Eski = (Get-Item $h[0]).GetValue($h[1], $null) }
'~    }
'~    ConvertTo-Json @($yedek) | Set-Content $regDosya -Encoding UTF8
'~    foreach ($h in $hedef) { Set-ItemProperty -Path $h[0] -Name $h[1] -Value $h[2] -Type $h[3] }
'~  }
'~  Boost-Uygula
'~}
'~$bFps.add_Click({
'~  if ($St.Boost) { Boost-Kapat; $St.Boost = $false; $bFps.Text = Cevir 'MAKSİMUM BOOST  •  KAPALI'; Secili $bFps $false }
'~  else { $St.Boost = $true; Boost-Ac; $bFps.Text = Cevir 'MAKSİMUM BOOST  •  AÇIK'; Secili $bFps $true }
'~})
'~$bPing.add_Click({
'~  $bPing.Enabled = $false
'~  $o = New-Object Net.NetworkInformation.Ping
'~  $satir = @()
'~  foreach ($hedef in @(@('Cloudflare', '1.1.1.1'), @('Google', '8.8.8.8'), @('Quad9', '9.9.9.9'))) {
'~    $pingYazi.Text = (Cevir 'Ölçülüyor: {0}') -f $hedef[0]
'~    $s = @()
'~    foreach ($i in 1..8) {
'~      try { $c = $o.Send($hedef[1], 800); if ($c.Status -eq 'Success') { $s += [double]$c.RoundtripTime } } catch { }
'~      [Windows.Forms.Application]::DoEvents()
'~    }
'~    if ($s.Count) {
'~      $ort = ($s | Measure-Object -Average).Average
'~      $fark = 0.0; for ($i = 1; $i -lt $s.Count; $i++) { $fark += [Math]::Abs($s[$i] - $s[$i - 1]) }
'~      $satir += (Cevir '{0}:  {1} ms   jitter {2} ms   kayıp {3}/8') -f $hedef[0], [int]$ort, [Math]::Round($fark / [Math]::Max(1, $s.Count - 1), 1), (8 - $s.Count)
'~    } else { $satir += '{0}:  -' -f $hedef[0] }
'~  }
'~  $pingYazi.Text = $satir -join "`n`n"
'~  $bPing.Enabled = $true
'~})
'~
'~function Gamma-Ayarla($karanlik, $gama, $ayrim) {
'~  $imza = "$karanlik|$gama|$ayrim"
'~  if ($imza -eq $St.GammaImza) { return }
'~  $normal = ($karanlik -eq 0 -and $gama -eq 100 -and $ayrim -eq 0)
'~  if (-not $St.Ramp) {
'~    if ($normal) { $St.GammaImza = $imza; return }
'~    $St.Ramp = [Api]::GetRamp()
'~    if (-not $St.Ramp) { return }
'~  }
'~  if ($normal) { $null = [Api]::SetRamp($St.Ramp); Remove-Item $gammaDosya -ErrorAction SilentlyContinue }
'~  else {
'~    Set-Content $gammaDosya $St.Ramp
'~    $null = [Api]::SetRamp([Renkler]::Ramp($karanlik, $gama, $ayrim))
'~  }
'~  $St.GammaImza = $imza
'~}
'~function Nisan-Resim($n) {
'~  return [Nisan]::Render($n, $Cfg.Sekil, $Cfg.Renk, $Cfg.PariltiRenk, $Cfg.Boyut, $Cfg.Kalinlik, $Cfg.Bosluk, $Cfg.Parilti, $Cfg.Kenar, $Cfg.Nokta, $Cfg.Aci)
'~}
'~
'~$zaman = New-Object Windows.Forms.Timer
'~$zaman.Interval = 100
'~$zaman.add_Tick({
'~  if ($St.Sayac % 30 -eq 0) {
'~    $St.Oyun = Oyun-Bul
'~    if ($St.Oyun) { $durum.Text = Cevir '● ROB RUN açık'; $durum.ForeColor = $vurgu } else { $durum.Text = Cevir "○ Oyun kapalı.`nSteam'den başlat."; $durum.ForeColor = $soluk }
'~    if ($St.Boost) { Boost-Uygula }
'~    try {
'~      $os = Get-CimInstance Win32_OperatingSystem
'~      $dolu = [int](100 - 100 * $os.FreePhysicalMemory / $os.TotalVisibleMemorySize)
'~      $sistem.Text = (Cevir 'RAM kullanımı: %{0}    •    Boş RAM: {1} GB') -f $dolu, ([Math]::Round($os.FreePhysicalMemory / 1MB, 1))
'~    } catch { $sistem.Text = '' }
'~  }
'~  $St.Sayac++
'~  $onde = $false
'~  if ($St.Oyun) {
'~    $kim = [uint32]0
'~    $null = [Api]::GetWindowThreadProcessId([Api]::GetForegroundWindow(), [ref]$kim)
'~    $onde = ($kim -eq $St.Oyun.Id)
'~  }
'~
'~  if (($renkAcik.Checked -and $onde) -or $renkOnizle.Checked) {
'~    $m = [Renkler]::Matris(($Cfg.Doygunluk / 100), ($Cfg.Kontrast / 100), ($Cfg.Parlaklik / 100), $Cfg.Ton, ($Cfg.Kirmizi / 100), ($Cfg.Yesil / 100), ($Cfg.Mavi / 100))
'~    Gamma-Ayarla $Cfg.Karanlik $Cfg.Gamma $Cfg.Ayrim
'~  } else {
'~    $m = [Renkler]::Matris(1, 1, 0, 0, 1, 1, 1)
'~    Gamma-Ayarla 0 100 0
'~  }
'~  $imza = $m -join ','
'~  if ($St.Mag -and $imza -ne $St.Matris) { $null = [Api]::MagSetFullscreenColorEffect($m); $St.Matris = $imza }
'~
'~  $ri = ($anahtarlar | ForEach-Object { $Cfg[$_] }) -join ','
'~  if ($ri -ne $St.RenkImza -and $sr.Visible) {
'~    $rm = [Renkler]::Matris(($Cfg.Doygunluk / 100), ($Cfg.Kontrast / 100), ($Cfg.Parlaklik / 100), $Cfg.Ton, ($Cfg.Kirmizi / 100), ($Cfg.Yesil / 100), ($Cfg.Mavi / 100))
'~    $eskiSahne = $renkKutu.Image
'~    $renkKutu.Image = [Sahne]::Renkli($sahneResim, $rm, [Renkler]::Ramp($Cfg.Karanlik, $Cfg.Gamma, $Cfg.Ayrim))
'~    if ($eskiSahne) { $eskiSahne.Dispose() }
'~    $St.RenkImza = $ri
'~  }
'~  $gorunum = "$($Cfg.Opaklik)|$($Cfg.KaydirX)|$($Cfg.KaydirY)|$($Cfg.Sekil)|$($Cfg.Renk)|$($Cfg.PariltiRenk)|$($Cfg.Boyut)|$($Cfg.Kalinlik)|$($Cfg.Bosluk)|$($Cfg.Parilti)|$($Cfg.Kenar)|$($Cfg.Nokta)|$($Cfg.Aci)"
'~  if ($gorunum -ne $St.Onizleme) {
'~    $eskiResim = $kutu.Image
'~    $r = Nisan-Resim 240
'~    $kutu.Image = [Sahne]::Nisanli($merkezResim, $r, $Cfg.Opaklik, $Cfg.KaydirX, $Cfg.KaydirY)
'~    $r.Dispose()
'~    if ($eskiResim) { $eskiResim.Dispose() }
'~    $St.Onizleme = $gorunum
'~  }
'~
'~  if (($nAcik.Checked -and $onde) -or $nOnizle.Checked) {
'~    if ($onde) { $orta = [Api]::Center($St.Oyun.MainWindowHandle) }
'~    else {
'~      $ekran = [Windows.Forms.Screen]::PrimaryScreen.Bounds
'~      $orta = New-Object Drawing.Point(([int]($ekran.Width / 2)), ([int]($ekran.Height / 2)))
'~    }
'~    $orta = New-Object Drawing.Point(($orta.X + $Cfg.KaydirX), ($orta.Y + $Cfg.KaydirY))
'~    if (-not $nisan.Visible) { $nisan.Show(); $St.Cizim = '' }
'~    $yeni = "$gorunum|$($Cfg.Opaklik)|$orta"
'~    if ($yeni -ne $St.Cizim) {
'~      $resim = Nisan-Resim 240
'~      $nisan.Draw($resim, $Cfg.Opaklik, $orta)
'~      $resim.Dispose()
'~      $St.Cizim = $yeni
'~    }
'~  } elseif ($nisan.Visible) { $nisan.Hide() }
'~})
'~
'~Genis-Geri
'~Sayfa-Ac 'Boost'
'~$form.ResumeLayout($false)
'~$form.PerformLayout()
'~# Windows ölçeklendirmesine (%100/%125/%150/%175) ve ekran boyutuna göre TEK SEFERDE ölçekle.
'~# AutoScaleMode kapalı olduğu için WinForms kendiliğinden ikinci kez ölçeklemez; çakışma/taşma burada önlenir.
'~$ekranGrafik = [Drawing.Graphics]::FromHwnd([IntPtr]::Zero)
'~$gercekDpi = $ekranGrafik.DpiX
'~$ekranGrafik.Dispose()
'~$dpiOrani = $gercekDpi / 96.0
'~$tamYuzde = [Math]::Abs($dpiOrani - 1.0) -lt 0.02
'~$ustSinir = if ($tamYuzde) { 1.08 } else { 1.0 }  # yalnızca %100 ölçekte birazcık ferahlık; diğerlerinde asla büyütme
'~$alan = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
'~$sigdirOrani = [Math]::Min([double]($alan.Height - 16) / $form.Height, [double]($alan.Width - 16) / $form.Width)
'~$olcek = [Math]::Max(0.6, [Math]::Min($dpiOrani * $ustSinir, $sigdirOrani))
'~if ([Math]::Abs($olcek - 1.0) -gt 0.005) { $form.Scale((New-Object Drawing.SizeF([single]$olcek, [single]$olcek))) }
'~$acilis = New-Object Windows.Forms.Timer
'~$acilis.Interval = 15
'~$acilis.add_Tick({ $form.Opacity = [Math]::Min(1.0, $form.Opacity + 0.07); if ($form.Opacity -ge 1) { $acilis.Stop() } })
'~$form.add_Shown({
'~  $null = [Api]::ShowWindow($form.Handle, 5); $form.Activate()
'~  [Api]::KoyuBaslik($form.Handle, ($Cfg.Tema -ne 'beyaz'))
'~  $acilis.Start(); $zaman.Start()
'~  $guncelZaman = New-Object Windows.Forms.Timer
'~  $guncelZaman.Interval = 4000
'~  $guncelZaman.add_Tick({ $guncelZaman.Stop(); $guncelZaman.Dispose(); Guncelleme-Kontrol $true })
'~  $guncelZaman.Start()
'~  # uygulama açıkken süresi dolarsa, yeniden başlatmayı beklemeden kilitler
'~  $lisansZaman = New-Object Windows.Forms.Timer
'~  $lisansZaman.Interval = 15 * 60 * 1000
'~  $lisansZaman.add_Tick({
'~    $kayitliSimdi = if (Test-Path -LiteralPath $lisansDosya) { Get-Content -LiteralPath $lisansDosya -Raw } else { '' }
'~    if ((Lisans-Durumu $kayitliSimdi) -ne 'ok') {
'~      $lisansZaman.Stop()
'~      if (-not (Lisans-Penceresi 'suresi' $true)) {
'~        if ($St.Mag) { $null = [Api]::MagUninitialize() }
'~        $St.Cikis = $true; $form.Close(); return
'~      }
'~      Lisans-Bilgi-Guncelle
'~      $lisansZaman.Start()
'~    }
'~  })
'~  $lisansZaman.Start()
'~})
'~$form.add_FormClosing({
'~  param($snd, $ev)
'~  if ($ev.CloseReason -eq 'UserClosing' -and -not $St.Cikis -and -not $St.Yeniden) {
'~    $ev.Cancel = $true
'~    Tepsiye-Al
'~    return
'~  }
'~  $zaman.Stop(); $gecis.Stop(); $acilis.Stop()
'~  $Cfg | ConvertTo-Json | Set-Content $ayarDosya -Encoding UTF8
'~  Boost-Kapat
'~  Genis-Geri
'~  Gamma-Ayarla 0 100 0
'~  if ($St.Mag) { $null = [Api]::MagSetFullscreenColorEffect([Renkler]::Matris(1, 1, 0, 0, 1, 1, 1)); $null = [Api]::MagUninitialize() }
'~  $nisan.Close()
'~})
'~# ---------- Sistem bilgisi ----------
'~$ss = $sayfalar.Sistem
'~$h = New-Object Baslik; $h.SetBounds(20, 6, 770, 48); $h.Text = Cevir 'Sistem'; $h.Alt = Cevir 'Donanım bilgisi ve geri alma'; $ss.Controls.Add($h)
'~$alanlar = 'İşletim sistemi', 'İşlemci', 'Ekran kartı', 'Sürücü', 'Bellek (RAM)', 'Ekran', 'Sistem diski'
'~$bilgi = @{}
'~$sk = Kutu $ss 20 66 770 286
'~$i = 0
'~foreach ($a in $alanlar) {
'~  $null = Yazi $sk 18 (14 + $i * 38) 170 30 (Cevir $a)
'~  $e = Yazi $sk 196 (14 + $i * 38) 556 34 '...'; $e.ForeColor = $koyu
'~  $bilgi[$a] = $e; $i++
'~}
'~$uyari = Yazi $ss 24 360 762 44 ''
'~$bYenile = Dugme $ss 20 410 250 40 'Yenile'
'~$bKopya = Dugme $ss 280 410 250 40 'Bilgileri kopyala'
'~$bEkranAyar = Dugme $ss 540 410 250 40 'Ekran ayarlarını aç'
'~function Sistem-Oku {
'~  $uyari.Text = ''
'~  try {
'~    $os = Get-CimInstance Win32_OperatingSystem
'~    $cpu = @(Get-CimInstance Win32_Processor)[0]
'~    $gpu = @(Get-CimInstance Win32_VideoController)
'~    $ram = @(Get-CimInstance Win32_PhysicalMemory)
'~    $disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$env:SystemDrive'"
'~    $ana = @($gpu | Where-Object { $_.CurrentRefreshRate }) + $gpu | Select-Object -First 1
'~    $bilgi['İşletim sistemi'].Text = "$($os.Caption) ($($os.OSArchitecture))"
'~    $bilgi['İşlemci'].Text = "$($cpu.Name.Trim())  •  $($cpu.NumberOfCores)C / $($cpu.NumberOfLogicalProcessors)T"
'~    $bilgi['Ekran kartı'].Text = ($gpu | ForEach-Object { $_.Name }) -join '  +  '
'~    $tarih = if ($ana.DriverDate) { $ana.DriverDate.ToString('dd.MM.yyyy') } else { '-' }
'~    $bilgi['Sürücü'].Text = "$($ana.DriverVersion)  •  $tarih"
'~    $gb = [Math]::Round(($ram | Measure-Object Capacity -Sum).Sum / 1GB)
'~    $bilgi['Bellek (RAM)'].Text = "$gb GB  •  $($ram[0].ConfiguredClockSpeed) MHz  •  x$($ram.Count)"
'~    $bilgi['Ekran'].Text = "$($ana.CurrentHorizontalResolution) x $($ana.CurrentVerticalResolution)  @  $($ana.CurrentRefreshRate) Hz"
'~    $bilgi['Sistem diski'].Text = (Cevir '{0} GB boş / {1} GB') -f [Math]::Round($disk.FreeSpace / 1GB), [Math]::Round($disk.Size / 1GB)
'~    $not = @()
'~    if ($ana.MaxRefreshRate -and $ana.CurrentRefreshRate -lt $ana.MaxRefreshRate - 2) { $not += Cevir 'Yenileme hızı desteklenenden düşük olabilir: ekran ayarlarını kontrol et.' }
'~    if ($gb -lt 8) { $not += Cevir '8 GB altı RAM oyunda takılmaya yol açabilir.' }
'~    if ($disk.FreeSpace -lt 15GB) { $not += Cevir 'Sistem diskinde boş alan az.' }
'~    $uyari.Text = $not -join "`n"
'~  } catch { $uyari.Text = (Cevir 'Bilgi okunamadı: {0}') -f "$_" }
'~  $St.SistemOkundu = $true
'~}
'~$ss.add_VisibleChanged({ if ($ss.Visible -and -not $St.SistemOkundu) { Sistem-Oku } })
'~$ss.AutoScroll = $true
'~$bYenile.add_Click({ Sistem-Oku })
'~$bKopya.add_Click({
'~  $metin = ($alanlar | ForEach-Object { '{0}: {1}' -f (Cevir $_), $bilgi[$_].Text }) -join "`r`n"
'~  [Windows.Forms.Clipboard]::SetText($metin)
'~  $uyari.Text = Cevir 'Kopyalandı.'
'~})
'~$bEkranAyar.add_Click({ Start-Process 'ms-settings:display' })
'~
'~$sl = Kutu $ss 20 622 770 150
'~$h = New-Object Baslik; $h.SetBounds(14, 10, 500, 40); $h.Text = Cevir 'Lisans'; $h.Alt = ''; $sl.Controls.Add($h)
'~$lisansKart = Ekle $sl 'LisansKart' 14 56 486 82 ''
'~$bLisansDegis = Dugme $sl 514 58 236 38 'Lisansı değiştir'
'~$bLisansKopya = Dugme $sl 514 100 236 32 'Cihaz kodunu kopyala'
'~function Lisans-Bilgi-Guncelle {
'~  $kalan = Lisans-Kalan-Gun
'~  if ($null -eq $kalan) {
'~    $lisansKart.Buyuk = [string][char]0x221E; $lisansKart.Oran = -1; $lisansKart.Ton = $vurgu
'~    $lisansKart.Alt2 = Cevir 'Süresiz lisans. Aktif.'
'~  } elseif ($kalan -le 3) {
'~    $lisansKart.Buyuk = "$([Math]::Max(0, $kalan))"; $lisansKart.Oran = [Math]::Max(0.03, $kalan / 30.0); $lisansKart.Ton = [Drawing.Color]::FromArgb(255, 86, 70)
'~    $lisansKart.Alt2 = Cevir 'gün kaldı — yenilemek için kurucuya ulaş'
'~  } elseif ($kalan -le 14) {
'~    $lisansKart.Buyuk = "$kalan"; $lisansKart.Oran = $kalan / 30.0; $lisansKart.Ton = [Drawing.Color]::FromArgb(255, 174, 60)
'~    $lisansKart.Alt2 = Cevir 'gün kaldı'
'~  } else {
'~    $lisansKart.Buyuk = "$kalan"; $lisansKart.Oran = [Math]::Min(1.0, $kalan / 30.0); $lisansKart.Ton = $vurgu
'~    $lisansKart.Alt2 = Cevir 'gün kaldı'
'~  }
'~  $lisansKart.Kod = (Cevir 'Cihaz kodu: {0}') -f (Cihaz-Kodu)
'~  $lisansKart.Invalidate()
'~}
'~$bLisansDegis.add_Click({ if (Lisans-Penceresi $null $false) { Lisans-Bilgi-Guncelle } })
'~$bLisansKopya.add_Click({
'~  [Windows.Forms.Clipboard]::SetText((Cihaz-Kodu))
'~  $eskiYazi = $bLisansKopya.Text
'~  $bLisansKopya.Text = Cevir 'Kopyalandı ✓'
'~  $kopyaZaman = New-Object Windows.Forms.Timer
'~  $kopyaZaman.Interval = 1200
'~  $kopyaZaman.add_Tick({ $kopyaZaman.Stop(); $kopyaZaman.Dispose(); $bLisansKopya.Text = $eskiYazi })
'~  $kopyaZaman.Start()
'~})
'~
'~$sgu = Kutu $ss 20 782 770 140
'~$h = New-Object Baslik; $h.SetBounds(14, 10, 500, 40); $h.Text = Cevir 'Güncelleme'; $h.Alt = ''; $sgu.Controls.Add($h)
'~$guncelYazi = Yazi $sgu 16 58 500 74 ((Cevir 'Sürüm: {0}') -f $Surum)
'~$bKontrol = Dugme $sgu 540 20 210 36 'Şimdi kontrol et'
'~$bGuncelle = Dugme $sgu 540 62 210 36 'Güncelle ve yeniden başlat'
'~Secili $bGuncelle $true
'~$bGuncelle.Visible = $false
'~function Surum-Karsilastir($a0, $b0) {
'~  $pa = @(($a0 -split '\.') | ForEach-Object { [int]("0$($_ -replace '\D', '')") })
'~  $pb = @(($b0 -split '\.') | ForEach-Object { [int]("0$($_ -replace '\D', '')") })
'~  for ($i = 0; $i -lt [Math]::Max($pa.Count, $pb.Count); $i++) {
'~    $x = if ($i -lt $pa.Count) { $pa[$i] } else { 0 }; $y = if ($i -lt $pb.Count) { $pb[$i] } else { 0 }
'~    if ($x -ne $y) { return [Math]::Sign($x - $y) }
'~  }
'~  return 0
'~}
'~function Guncelleme-Kontrol-Cekirdek {
'~  # UI'dan bağımsız: hem Sistem sekmesi hem de açılıştaki zorunlu kontrol bunu kullanır
'~  if (-not $GuncelAdresi) { return @{ Durum = 'kapali' } }
'~  try {
'~    $bilgi = Invoke-RestMethod -Uri $GuncelAdresi -TimeoutSec 6 -UseBasicParsing
'~    if ((Surum-Karsilastir $bilgi.surum $Surum) -gt 0) { return @{ Durum = 'yeni'; Bilgi = $bilgi } }
'~    return @{ Durum = 'tamam'; Bilgi = $bilgi }
'~  } catch { return @{ Durum = 'hata'; Hata = "$_" } }
'~}
'~function Guncelleme-Indir-Uygula($bilgi) {
'~  # başarılı olursa işlem çıkış yapar ve geri dönmez; başarısız olursa hata metnini döndürür
'~  try {
'~    if ($env:AIMPLUS_EXE) {
'~      if (-not $bilgi.exe_url) { throw 'exe_url yok' }
'~      $gecici = Join-Path $env:TEMP 'AimPlus_yeni.exe'
'~      Invoke-WebRequest -Uri $bilgi.exe_url -OutFile $gecici -UseBasicParsing
'~      if ($bilgi.exe_sha256 -and (Get-FileHash $gecici -Algorithm SHA256).Hash -ne $bilgi.exe_sha256.ToUpperInvariant()) { throw (Cevir 'Dosya doğrulaması başarısız.') }
'~      $bat = Join-Path $env:TEMP 'aimplus_guncelle.bat'
'~      $icerik = "@echo off`r`ntimeout /t 2 /nobreak >nul`r`ncopy /y `"$gecici`" `"$env:AIMPLUS_EXE`" >nul`r`ndel `"$gecici`"`r`nstart `"`" `"$env:AIMPLUS_EXE`"`r`ndel `"%~f0`"`r`n"
'~      Set-Content -LiteralPath $bat -Value $icerik -Encoding ASCII
'~      Start-Process cmd -ArgumentList "/c `"$bat`"" -WindowStyle Hidden
'~    } else {
'~      if (-not $bilgi.vbs_url) { throw 'vbs_url yok' }
'~      $gecici = Join-Path $env:TEMP 'AimPlus_yeni.vbs'
'~      Invoke-WebRequest -Uri $bilgi.vbs_url -OutFile $gecici -UseBasicParsing
'~      if ($bilgi.vbs_sha256 -and (Get-FileHash $gecici -Algorithm SHA256).Hash -ne $bilgi.vbs_sha256.ToUpperInvariant()) { throw (Cevir 'Dosya doğrulaması başarısız.') }
'~      Copy-Item -LiteralPath $gecici -Destination $env:SELF -Force
'~      Remove-Item -LiteralPath $gecici -Force
'~    }
'~    if (Get-Variable -Name tepsi -Scope Script -ErrorAction SilentlyContinue) { $tepsi.Visible = $false }
'~    if (Get-Variable -Name tek -Scope Script -ErrorAction SilentlyContinue) { $tek.ReleaseMutex() }
'~    exit
'~  } catch { return "$_" }
'~}
'~function Guncelleme-Kontrol($sessiz) {
'~  if (-not $sessiz) { $guncelYazi.Text = Cevir 'Kontrol ediliyor...'; [Windows.Forms.Application]::DoEvents() }
'~  $sonuc = Guncelleme-Kontrol-Cekirdek
'~  if ($sonuc.Durum -eq 'kapali') { if (-not $sessiz) { $guncelYazi.Text = (Cevir 'Sürüm: {0}') -f $Surum; $guncelYazi.Text += "`n" + (Cevir 'Güncelleme adresi ayarlanmamış.') }; return }
'~  if ($sonuc.Durum -eq 'hata') { $guncelYazi.Text = (Cevir 'Kontrol edilemedi: {0}') -f $sonuc.Hata; return }
'~  $St.GuncelBilgi = $sonuc.Bilgi
'~  if ($sonuc.Durum -eq 'yeni') {
'~    $guncelYazi.Text = (Cevir 'Yeni sürüm var: {0}') -f $sonuc.Bilgi.surum
'~    if ($sonuc.Bilgi.notlar) { $guncelYazi.Text += "`n$($sonuc.Bilgi.notlar)" }
'~    $bGuncelle.Visible = $true
'~    if (-not $St.GuncelBildirildi) {
'~      $St.GuncelBildirildi = $true
'~      $tepsi.ShowBalloonTip(4000, 'AimPlus', ((Cevir 'Yeni sürüm var: {0}. Sistem sekmesinden güncelleyebilirsin.') -f $sonuc.Bilgi.surum), 'Info')
'~    }
'~  } else {
'~    $guncelYazi.Text = (Cevir 'Sürüm: {0}') -f $Surum; $guncelYazi.Text += "`n" + (Cevir 'Güncel sürümü kullanıyorsun.')
'~    $bGuncelle.Visible = $false
'~  }
'~}
'~function Guncelle-Uygula {
'~  $bilgi = $St.GuncelBilgi
'~  if (-not $bilgi) { return }
'~  $soru = (Cevir 'AimPlus {0} sürümüne güncellenecek ve yeniden başlayacak. Devam edilsin mi?') -f $bilgi.surum
'~  if ([Windows.Forms.MessageBox]::Show($soru, 'AimPlus', 'YesNo') -ne 'Yes') { return }
'~  $guncelYazi.Text = Cevir 'İndiriliyor...'; [Windows.Forms.Application]::DoEvents()
'~  $hata = Guncelleme-Indir-Uygula $bilgi
'~  if ($hata) { $guncelYazi.Text = (Cevir 'Güncellenemedi: {0}') -f $hata }
'~}
'~$bKontrol.add_Click({ Guncelleme-Kontrol $false })
'~$bGuncelle.add_Click({ Guncelle-Uygula })
'~
'~
'~# ---------- Her şeyi geri al ----------
'~$sg2 = Kutu $ss 20 462 770 150
'~$bGeri = Dugme $sg2 16 14 738 48 'Her şeyi geri al'
'~$bGeri.Font = New-Object Drawing.Font('Trebuchet MS', 13, [Drawing.FontStyle]::Bold)
'~Secili $bGeri $true
'~$geriYazi = Yazi $sg2 18 72 734 68 'Boost, grafik, renk, crosshair ve geniş ekran eski haline döner. Silinen geçici dosyalar ve kapatılan programlar geri gelmez.'
'~function Hepsini-Geri-Al {
'~  $soru = Cevir 'AimPlus değişiklikleri geri alınsın mı?'
'~  if ([Windows.Forms.MessageBox]::Show($soru, 'AimPlus', 'YesNo') -ne 'Yes') { return }
'~  $hata = @()
'~  try { Boost-Durum $false; Boost-Kapat } catch { $hata += 'Boost' }
'~  try { $renkOnizle.Checked = $false; $renkAcik.Checked = $false; Gamma-Ayarla 0 100 0 } catch { $hata += Cevir 'Renk' }
'~  try { $nOnizle.Checked = $false; $nAcik.Checked = $false } catch { $hata += 'Crosshair' }
'~  if (Oyun-Bul) {
'~    $geriYazi.Text = Cevir 'Oyun açık: grafik ve çözünürlük geri alınamadı. Oyunu kapatıp tekrar bas.'
'~    return
'~  }
'~  try { $genisAc.Checked = $false; Genis-Geri } catch { $hata += Cevir 'Geniş' }
'~  try { Seviye-Sec 'Kapalı'; Grafik-Uygula } catch { $hata += Cevir 'Grafik' }
'~  if ($hata.Count) { $geriYazi.Text = (Cevir 'Geri alınamayanlar: {0}') -f ($hata -join ', ') }
'~  else { $geriYazi.Text = (Cevir 'Geri alma tamamlandı.') + "`n" + $gDurum.Text }
'~}
'~$bGeri.add_Click({ Hepsini-Geri-Al })
'~
'~# ---------- Sistem tepsisi ----------
'~$tepsi = New-Object Windows.Forms.NotifyIcon
'~$tepsi.Icon = $uygulamaIkonu; $tepsi.Text = 'AimPlus'
'~function Pencere-Ac {
'~  $form.Show(); $form.WindowState = 'Normal'
'~  $null = [Api]::ShowWindow($form.Handle, 5); $form.Activate()
'~}
'~$tm = New-Object Windows.Forms.ContextMenuStrip
'~($tm.Items.Add((Cevir "AimPlus'ı aç"))).add_Click({ Pencere-Ac })
'~($tm.Items.Add((Cevir 'Her şeyi geri al'))).add_Click({ Pencere-Ac; Sayfa-Ac 'Sistem'; Hepsini-Geri-Al })
'~($tm.Items.Add((Cevir 'Çıkış'))).add_Click({ $St.Cikis = $true; $form.Close() })
'~$tepsi.ContextMenuStrip = $tm
'~$tepsi.add_MouseDoubleClick({ Pencere-Ac })
'~function Tepsiye-Al {
'~  # ayarlar pencere gizlenirken de kaydedilir
'~  $Cfg | ConvertTo-Json | Set-Content $ayarDosya -Encoding UTF8
'~  $tepsi.Visible = $true
'~  $form.Hide()
'~  if (-not $St.Balon) { $St.Balon = $true; $tepsi.ShowBalloonTip(3000, 'AimPlus', (Cevir 'Arka planda çalışıyor. Açmak için simgeye çift tıkla.'), 'Info') }
'~}
'~$form.add_Resize({ if ($form.WindowState -eq 'Minimized') { Tepsiye-Al } })
'~$form.add_VisibleChanged({ if ($form.Visible) { $tepsi.Visible = $false } })
'~$form.add_FormClosed({ $tepsi.Visible = $false; $tepsi.Dispose() })
'~
'~foreach ($sayfa in $sayfalar.Values) {
'~  foreach ($c in @($sayfa.Controls)) {
'~    if ($c.GetType().Name -ne 'Label') { continue }
'~    $c.Tag = 'yumusak'; $c.Visible = $false
'~    $c.add_TextChanged({ param($snd, $ev) $snd.Parent.Invalidate($false) })
'~  }
'~}
'~$ters = New-Object 'Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)
'~foreach ($k in $EN.Keys) { if ($k -cne 'low' -and $k -cne 'medium' -and $k -cne 'kendi') { $ters[[string]$EN[$k]] = [string]$k } }
'~function Cevir-Metin($s) {
'~  if (-not $s) { return $s }
'~  if ($Cfg.Dil -eq 'en') { if ($EN.ContainsKey([string]$s)) { return $EN[[string]$s] } }
'~  elseif ($ters.ContainsKey([string]$s)) { return $ters[[string]$s] }
'~  return $s
'~}
'~function Dil-Gez($c) {
'~  if ($c -isnot [Windows.Forms.TextBox] -and $c -isnot [Windows.Forms.ComboBox]) {
'~    foreach ($ozellik in 'Text', 'Alt', 'Ust', 'Ad') {
'~      if ($c.PSObject.Properties[$ozellik]) {
'~        $eski = [string]$c.$ozellik; $yeni = Cevir-Metin $eski
'~        if ($yeni -cne $eski) { $c.$ozellik = $yeni }
'~      }
'~    }
'~  }
'~  foreach ($alt in $c.Controls) { Dil-Gez $alt }
'~  $c.Invalidate()
'~}
'~function Dil-Uygula($dil) {
'~  $Cfg.Dil = $dil
'~  foreach ($k in $dilDugme.Keys) { Secili $dilDugme[$k] ($k -eq $dil) }
'~  [Sahne]::OnceYazi = if ($dil -eq 'en') { 'BEFORE' } else { "$([char]0x00D6)NCE" }
'~  [Sahne]::SonraYazi = if ($dil -eq 'en') { 'AFTER' } else { 'SONRA' }
'~  Dil-Gez $form
'~  foreach ($o in $tm.Items) { $o.Text = Cevir-Metin $o.Text }
'~  $i = $sekil.SelectedIndex
'~  $sekil.Items.Clear(); $sekil.Items.AddRange(@($sekiller | ForEach-Object { Cevir $_ }))
'~  $sekil.SelectedIndex = $i
'~  for ($i = 0; $i -lt $durumYazilari.Count; $i++) { $durumYazilari[$i].Text = Cevir $durumIlk[$i] }
'~  if ($genisAc.Checked -and $St.Genis) {
'~    $coz = $St.Genis.Split('x')
'~    $gnDurum.Text = (Cevir 'Açık: {0}x{1}. Şimdi oyunu Steam''den başlat.') -f $coz[0], $coz[1]
'~  } else { $gnDurum.Text = Cevir 'Kapalı. Normal görüntü.' }
'~  Seviye-Sec $St.Seviye
'~  Onizleme-Guncelle
'~  $St.Sayac = 0; $St.RenkImza = ''; $St.SistemOkundu = $false
'~  if ($ss.Visible) { Sistem-Oku }
'~  $Cfg | ConvertTo-Json | Set-Content $ayarDosya -Encoding UTF8
'~}
'~$durumYazilari = @($pingYazi, $tempYazi, $gDurum, $geriYazi, $uyari, $kodYazi, $agYazi)
'~$durumIlk = @($durumYazilari | ForEach-Object { if ($ters.ContainsKey([string]$_.Text)) { $ters[[string]$_.Text] } else { [string]$_.Text } })
'~Dil-Uygula $Cfg.Dil
'~
'~$politikaTR = @'
'~AIMPLUS GİZLİLİK POLİTİKASI VE KULLANIM KOŞULLARI
'~
'~1. KAPSAM VE KABUL
'~Uygulamayı kullanarak bu metni okuduğunuzu ve kabul ettiğinizi beyan edersiniz. Kabul etmiyorsanız uygulamayı kullanmayın. 18 yaşından küçükseniz ebeveyn veya yasal temsilci onayı gerekir.
'~
'~2. VERİLER
'~AimPlus hesap istemez, telemetri toplamaz ve geliştiriciye veri göndermez. Ayarlar, yedekler ve kabul tarihi yalnızca bilgisayarınızda (%APPDATA%\RobRunPanel) tutulur. Sistem sekmesindeki donanım bilgisi cihazda okunur; yalnızca siz "kopyala" derseniz panoya alınır. Bu klasörü uygulama kapalıyken silebilirsiniz; önce "Her şeyi geri al" kullanın, çünkü yedekler de silinir.
'~Lisans için Windows kimliğinizden bir cihaz kodu üretilir; bu kod yalnızca siz gönderirseniz geliştiriciye ulaşır. Lisans anahtarı bu klasörde saklanır.
'~
'~3. İNTERNET VE ÜÇÜNCÜ TARAFLAR
'~Ping testi 1.1.1.1, 8.8.8.8 ve 9.9.9.9 adreslerine paket gönderir; bu hizmetler IP adresinizi görebilir. Discord bağlantıları kendi politikalarına tabidir. Güncelleme kontrolü açıksa (geliştirici tarafından ayarlanmışsa) uygulama, yeni sürüm olup olmadığını öğrenmek için geliştiricinin belirlediği bir adrese bağlanır; bu bağlantı kişisel veri göndermez.
'~
'~4. SİSTEM DEĞİŞİKLİKLERİ
'~Seçtiğiniz özellikler güç planı, işlem önceliği, ekran, kullanıcı kayıt defteri ve oyun ayar dosyasını değiştirebilir, programları kapatabilir, eski geçici dosyaları silebilir. Geri alma her durumu garanti etmez; silinen dosyalar ve kaydedilmemiş işler geri gelmez. Önemli verilerinizi yedeklemek sizin sorumluluğunuzdadır.
'~
'~5. FİKRİ HAKLAR VE LİSANS
'~Yalnızca kişisel, ticari olmayan, devredilemez kullanım izni verilir. İzinsiz kopyalama, dağıtma, satma, değiştirme, yeniden markalama, kurucu bilgisini kaldırma ve (yasanın izin verdiği haller dışında) tersine mühendislik yasaktır. İhlalde kullanım izni kendiliğinden sona erer.
'~
'~6. OYUN KURALLARI VE BAN RİSKİ
'~Crosshair, renk, çözünürlük ve ayar değişiklikleri bir oyunun kurallarına aykırı sayılabilir. Kuralları kontrol etmek sizin sorumluluğunuzdadır. AimPlus; ROB RUN, yapımcıları, Steam veya Microsoft ile bağlantılı değildir.
'~
'~7. GARANTİ VE SORUMLULUK
'~Uygulama "olduğu gibi" sunulur; performans, FPS, ping veya uyumluluk garantisi yoktur. Yasaların izin verdiği en geniş ölçüde; ban, hesap veya veri kaybı, yazılım ya da donanım arızası, kazanç kaybı ve dolaylı zararlardan sorumluluk kabul edilmez. Kasıt, ağır kusur ve tüketici mevzuatından doğan, sözleşmeyle kaldırılamayan haklarınız saklıdır.
'~
'~8. DEĞİŞİKLİKLER VE İLETİŞİM
'~Koşullar değişirse yeni sürüm için onayınız tekrar istenir. KVKK ve ilgili mevzuat kapsamındaki soru ve talepleriniz için: https://discord.gg/Zfgbjx66MR
'~
'~'@
'~$politikaEN = @'
'~AIMPLUS PRIVACY POLICY AND TERMS
'~
'~1. By using the app you accept these terms. Under 18 requires parental or guardian consent.
'~2. No account, no telemetry, nothing sent to the developer. If enabled by the developer, the app may contact an update address to check for a new version; this contains no personal data. Settings, backups and your acceptance date stay in %APPDATA%\RobRunPanel. Hardware info is read locally and copied only when you ask. Undo changes before deleting that folder.
'~   A device code derived from your Windows ID is used for licensing; it reaches the developer only if you send it.
'~3. The ping test contacts 1.1.1.1, 8.8.8.8 and 9.9.9.9, which can see your IP address. Discord links follow their own policies.
'~4. Features you choose may change power plan, priority, display, user registry and game settings, close programs and delete old temporary files. Undo is not guaranteed; deleted files and unsaved work are not restored. Back up important data.
'~5. Personal, non-commercial, non-transferable use only. No copying, distribution, sale, modification, rebranding, removal of founder credit, or reverse engineering except where law allows.
'~6. Overlays, color, resolution and setting changes may breach a game's rules; checking them is your responsibility. Not affiliated with ROB RUN, its developers, Steam or Microsoft.
'~7. Provided "as is". To the fullest extent permitted by law, no liability for bans, account or data loss, software or hardware damage, lost profit or indirect losses. Rights that cannot be waived by law are not affected.
'~8. Changed terms require new acceptance. Contact: https://discord.gg/Zfgbjx66MR
'~
'~'@
'~function Politika-Goster($oku) {
'~  $p = New-Object Windows.Forms.Form
'~  $p.SuspendLayout()
'~  $p.AutoScaleDimensions = New-Object Drawing.SizeF(96, 96); $p.AutoScaleMode = 'Dpi'
'~  $p.Text = 'AimPlus - ' + (Cevir 'Gizlilik politikası'); $p.Icon = $uygulamaIkonu
'~  $p.ClientSize = New-Object Drawing.Size(640, 520)
'~  $p.FormBorderStyle = 'FixedDialog'; $p.MaximizeBox = $false; $p.MinimizeBox = $false
'~  $p.StartPosition = 'CenterScreen'; $p.BackColor = $zemin; $p.ForeColor = $koyu; $p.Font = $form.Font
'~  $h = New-Object Baslik; $h.SetBounds(20, 14, 464, 48); $h.Text = Cevir 'Gizlilik politikası'; $h.Alt = 'AimPlus'; $p.Controls.Add($h)
'~  $m = Ekle $p 'TextBox' 20 74 600 374 ''
'~  $m.Multiline = $true; $m.ReadOnly = $true; $m.ScrollBars = 'Vertical'; $m.BackColor = $yan; $m.ForeColor = $koyu
'~  $metin = if ($Cfg.Dil -eq 'en') { $politikaEN } else { $politikaTR }
'~  $m.Text = $metin -replace "`r?`n", "`r`n"
'~  $m.Select(0, 0); $m.TabStop = $false
'~  if ($oku) {
'~    $k = Dugme $p 220 464 200 40 'Kapat'
'~    $k.DialogResult = 'Cancel'; $p.CancelButton = $k
'~  } else {
'~    $r = Dugme $p 20 464 290 40 'Reddet ve çık'
'~    $r.DialogResult = 'Cancel'; $p.CancelButton = $r
'~    $k = Dugme $p 330 464 290 40 'Kabul ediyorum'
'~    Secili $k $true
'~    $k.DialogResult = 'OK'
'~  }
'~  $bd = Dugme $p 496 20 124 36 'Language: TR / EN'
'~  $bd.add_Click({
'~    Dil-Uygula $(if ($Cfg.Dil -eq 'en') { 'tr' } else { 'en' })
'~    $m.Text = $(if ($Cfg.Dil -eq 'en') { $politikaEN } else { $politikaTR }) -replace "`r?`n", "`r`n"
'~    $m.Select(0, 0)
'~    Dil-Gez $p
'~    $p.Text = 'AimPlus - ' + (Cevir 'Gizlilik politikası')
'~  })
'~  $p.ResumeLayout($false); $p.PerformLayout()
'~  # uygulama gizli PowerShell'den başlar: pencere açıkça gösterilmeli
'~  $p.add_Shown({ param($snd, $ev) $null = [Api]::ShowWindow($snd.Handle, 5); $snd.Activate(); [Api]::KoyuBaslik($snd.Handle, ($Cfg.Tema -ne 'beyaz')) })
'~  $sonuc = $p.ShowDialog()
'~  $p.Dispose()
'~  return ($sonuc -eq 'OK')
'~}
'~$politikaDosya = Join-Path $dir 'politika-v4.txt'
'~if (-not (Test-Path -LiteralPath $politikaDosya)) {
'~  if (-not (Politika-Goster $false)) {
'~    if ($St.Mag) { $null = [Api]::MagUninitialize() }
'~    exit
'~  }
'~  Set-Content -LiteralPath $politikaDosya -Value (Get-Date -Format o)
'~}
'~# ---------- Lisans: anahtar bu bilgisayara özel ve kurucu tarafından imzalanır ----------
'~$acikAnahtar = '<RSAKeyValue><Modulus>2f3VkUt+H0W/QjfS7Utz1NH21sNKf0pdj2BV8TiqdQ70szmt7caNAwpehFk3SLFBOoY08U30wymMFNcJ5NViq9u0sufqBPzgEiRmqgkO0evsl8N3DigrH8a8Kft1f8fjV9ZzXTPwigJrfC/1eaiuW3YBu0xoFk3JpkdtWofTlpIOpEEU3tzaqR6lZLRKin+PaMJ+3Yxp7LyPmDS2tijZEnsUJXXqZqMaMmRicmQuoTHeIZH75jmQj/PEI+jiXt0XCe5Fzj8uD8WXGtYv8wO+LN43hF5lk1IyVNh7e5kVbXBpS3S2QqUyrGQcQojD2P0MgBNUj/RBOXMwyy2KvMrCoQ==</Modulus><Exponent>AQAB</Exponent></RSAKeyValue>'
'~$lisansDosya = Join-Path $dir 'lisans.txt'
'~function Cihaz-Kodu {
'~  $g = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Cryptography' -Name MachineGuid).MachineGuid
'~  $h = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes("AimPlus|$g"))
'~  return ([BitConverter]::ToString($h, 0, 8).Replace('-', '') -replace '(.{4})(?!$)', '$1-')
'~}
'~# dönüş: 'ok', 'gecersiz' veya 'suresi'
'~function Lisans-Durumu($anahtar) {
'~  $script:LisansBitisStr = $null
'~  $m = [regex]::Match(("$anahtar" -replace '\s', ''), '^AP-(\d{8})\.([A-Za-z0-9+/=]{300,400})$')
'~  if (-not $m.Success) { return 'gecersiz' }
'~  try {
'~    $rsa = New-Object Security.Cryptography.RSACryptoServiceProvider
'~    $rsa.FromXmlString($acikAnahtar)
'~    $veri = [Text.Encoding]::UTF8.GetBytes("$(Cihaz-Kodu)|$($m.Groups[1].Value)")
'~    $ok = $rsa.VerifyData($veri, [Security.Cryptography.CryptoConfig]::MapNameToOID('SHA256'), [Convert]::FromBase64String($m.Groups[2].Value))
'~  } catch { return 'gecersiz' }
'~  if (-not $ok) { return 'gecersiz' }
'~  $script:LisansBitisStr = $m.Groups[1].Value
'~  # 00000000 = süresiz
'~  if ($m.Groups[1].Value -ne '00000000' -and $m.Groups[1].Value -lt (Get-Date).ToString('yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)) { return 'suresi' }
'~  return 'ok'
'~}
'~function Lisans-Kalan-Gun {
'~  if (-not $script:LisansBitisStr -or $script:LisansBitisStr -eq '00000000') { return $null }
'~  $bitis = [datetime]::ParseExact($script:LisansBitisStr, 'yyyyMMdd', [Globalization.CultureInfo]::InvariantCulture)
'~  return [int][Math]::Ceiling(($bitis - (Get-Date).Date).TotalDays)
'~}
'~function Lisans-Penceresi($ilkDurum, $zorunlu = $true) {
'~  $kod = Cihaz-Kodu
'~  $p = New-Object Windows.Forms.Form
'~  $p.SuspendLayout()
'~  $p.AutoScaleDimensions = New-Object Drawing.SizeF(96, 96); $p.AutoScaleMode = 'Dpi'
'~  $p.Text = 'AimPlus'; $p.Icon = $uygulamaIkonu
'~  $p.ClientSize = New-Object Drawing.Size(560, 520)
'~  $p.FormBorderStyle = 'FixedDialog'; $p.MaximizeBox = $false; $p.MinimizeBox = $false
'~  $p.StartPosition = 'CenterScreen'; $p.BackColor = $zemin; $p.ForeColor = $koyu; $p.Font = $form.Font
'~  $ag = New-Object Hareketli; $ag.BackColor = $zemin; $ag.SetBounds(0, 0, 560, 520); $p.Controls.Add($ag)
'~  $h = New-Object Baslik; $h.SetBounds(20, 14, 380, 48); $h.Text = Cevir 'Lisans girişi'; $h.Alt = 'AimPlus'; $ag.Controls.Add($h)
'~  $bd = Dugme $ag 412 20 128 36 'Language: TR / EN'
'~  $k1 = Kutu $ag 20 74 520 130
'~  $null = Yazi $k1 16 12 488 22 'Cihaz kodun (anahtar almak için kurucuya gönder):'
'~  $kutuKod = Ekle $k1 'TextBox' 16 40 360 32 ''
'~  $kutuKod.ReadOnly = $true; $kutuKod.Text = $kod; $kutuKod.BackColor = $yan; $kutuKod.ForeColor = $koyu
'~  $kutuKod.Font = New-Object Drawing.Font('Consolas', 11)
'~  $bk = Dugme $k1 388 38 116 36 'Kopyala'
'~  $null = Yazi $k1 16 78 300 40 'KEY almak için web sitesinden talep açabilirsin:'
'~  $bKeyTalep = Dugme $k1 324 78 180 40 'KEY talep et'
'~  Secili $bKeyTalep $true
'~  $bKeyTalep.add_Click({ Start-Process $KeyTalepSayfasi })
'~  $k2 = Kutu $ag 20 216 520 168
'~  $null = Yazi $k2 16 12 488 22 'Lisans anahtarı:'
'~  $giris = Ekle $k2 'TextBox' 16 40 488 74 ''
'~  $giris.Multiline = $true; $giris.BackColor = $yan; $giris.ForeColor = $koyu
'~  $giris.Font = New-Object Drawing.Font('Consolas', 9.5)
'~  $bg = Dugme $k2 16 122 488 36 'Giriş yap'
'~  Secili $bg $true
'~  $mesaj = Yazi $ag 20 396 520 44 ''
'~  if ($ilkDurum -eq 'suresi') { $mesaj.Text = Cevir 'Lisansının süresi dolmuş.' }
'~  $bdc = Dugme $ag 20 452 153 36 'Discord sunucusu'
'~  $bwl = Dugme $ag 181 452 153 36 'Web sitesi'
'~  $bc = Dugme $ag 342 452 153 36 (if ($zorunlu) { 'Çıkış' } else { 'Kapat' })
'~  $bc.DialogResult = 'Cancel'; $p.CancelButton = $bc; $p.AcceptButton = $bg
'~  $bk.add_Click({ [Windows.Forms.Clipboard]::SetText($kod); $mesaj.Text = Cevir 'Kopyalandı.' })
'~  $bdc.add_Click({ Start-Process $DiscordDavet })
'~  $bwl.add_Click({ Start-Process $WebSite })
'~  $bd.add_Click({ Dil-Uygula $(if ($Cfg.Dil -eq 'en') { 'tr' } else { 'en' }); $mesaj.Text = Cevir-Metin $mesaj.Text; Dil-Gez $p })
'~  $bg.add_Click({
'~    $d = Lisans-Durumu $giris.Text
'~    if ($d -eq 'ok') {
'~      Set-Content -LiteralPath $lisansDosya -Value ($giris.Text -replace '\s', '')
'~      $p.DialogResult = 'OK'
'~    } elseif ($d -eq 'suresi') { $mesaj.Text = Cevir 'Lisansının süresi dolmuş.' }
'~    else { $mesaj.Text = Cevir 'Geçersiz anahtar ya da bu bilgisayara ait değil.' }
'~  })
'~  $p.ResumeLayout($false); $p.PerformLayout()
'~  $p.add_Shown({ param($snd, $ev) $null = [Api]::ShowWindow($snd.Handle, 5); $snd.Activate(); [Api]::KoyuBaslik($snd.Handle, ($Cfg.Tema -ne 'beyaz')) })
'~  $sonuc = $p.ShowDialog()
'~  $p.Dispose()
'~  return ($sonuc -eq 'OK')
'~}
'~$kayitli = if (Test-Path -LiteralPath $lisansDosya) { Get-Content -LiteralPath $lisansDosya -Raw } else { '' }
'~$durumL = Lisans-Durumu $kayitli
'~if ($durumL -ne 'ok') {
'~  if (-not (Lisans-Penceresi $durumL $true)) {
'~    if ($St.Mag) { $null = [Api]::MagUninitialize() }
'~    exit
'~  }
'~}
'~# TEK GÜVENİLİR KAYNAK: gerçek lisans süresi ($script:LisansBitisStr) artık kesinleşti; Sistem sekmesindeki
'~# kart bundan sonra, yalnızca burada bir kez doldurulur. Tema değişimi ve menü geçişleri bu değeri bir daha hesaplamaz.
'~Lisans-Bilgi-Guncelle
'~
'~# ---------- Zorunlu güncelleme: yeni sürüm varsa güncellemeden kullanılamaz ----------
'~# İnternete erişilemiyorsa (ör. çevrimdışı) kilitlemez; yalnızca kesin olarak yeni bir sürüm bulunduğunda bloklar.
'~function Zorunlu-Guncelleme-Penceresi($bilgi) {
'~  $p = New-Object Windows.Forms.Form
'~  $p.SuspendLayout()
'~  $p.AutoScaleDimensions = New-Object Drawing.SizeF(96, 96); $p.AutoScaleMode = 'Dpi'
'~  $p.Text = 'AimPlus'; $p.Icon = $uygulamaIkonu
'~  $p.ClientSize = New-Object Drawing.Size(520, 420)
'~  $p.FormBorderStyle = 'FixedDialog'; $p.MaximizeBox = $false; $p.MinimizeBox = $false
'~  $p.StartPosition = 'CenterScreen'; $p.BackColor = $zemin; $p.ForeColor = $koyu; $p.Font = $form.Font
'~  $p.ControlBox = $false
'~  $ag = New-Object Hareketli; $ag.BackColor = $zemin; $ag.SetBounds(0, 0, 520, 420); $p.Controls.Add($ag)
'~  $h = New-Object Baslik; $h.SetBounds(20, 14, 340, 48); $h.Text = Cevir 'Güncelleme gerekli'; $h.Alt = 'AimPlus'; $ag.Controls.Add($h)
'~  $bd = Dugme $ag 372 20 128 36 'Language: TR / EN'
'~  $k1 = Kutu $ag 20 74 480 220
'~  $null = Yazi $k1 16 14 448 26 ((Cevir 'Yeni sürüm: {0}') -f $bilgi.surum) 12
'~  $notYazi = Ekle $k1 'TextBox' 16 48 448 156 ''
'~  $notYazi.Multiline = $true; $notYazi.ReadOnly = $true; $notYazi.ScrollBars = 'Vertical'
'~  $notYazi.BackColor = $yan; $notYazi.ForeColor = $koyu
'~  $notYazi.Text = if ($bilgi.notlar) { "$($bilgi.notlar)" } else { Cevir 'Devam etmek için güncellemen gerekiyor.' }
'~  $durumYaz = Yazi $ag 20 306 480 36 (Cevir 'Devam etmeden önce güncellemen gerekiyor.')
'~  $bGit = Dugme $ag 20 352 480 44 'Güncelle ve yeniden başlat'
'~  Secili $bGit $true
'~  $bc = Dugme $ag 20 400 230 40 'Çıkış'
'~  $bd.add_Click({ Dil-Uygula $(if ($Cfg.Dil -eq 'en') { 'tr' } else { 'en' }); $durumYaz.Text = Cevir-Metin $durumYaz.Text; Dil-Gez $p })
'~  $bc.DialogResult = 'Cancel'; $p.CancelButton = $bc
'~  $bGit.add_Click({
'~    $bGit.Enabled = $false; $bc.Enabled = $false
'~    $durumYaz.Text = Cevir 'İndiriliyor, lütfen bekle...'
'~    [Windows.Forms.Application]::DoEvents()
'~    $hata = Guncelleme-Indir-Uygula $bilgi
'~    if ($hata) {
'~      $durumYaz.Text = (Cevir 'Güncellenemedi: {0}') -f $hata
'~      $bGit.Enabled = $true; $bc.Enabled = $true
'~    }
'~  })
'~  $p.ResumeLayout($false); $p.PerformLayout()
'~  $p.add_Shown({ param($snd, $ev) $null = [Api]::ShowWindow($snd.Handle, 5); $snd.Activate(); [Api]::KoyuBaslik($snd.Handle, ($Cfg.Tema -ne 'beyaz')) })
'~  $sonuc = $p.ShowDialog()
'~  $p.Dispose()
'~  return ($sonuc -eq 'OK')
'~}
'~$guncelSonucBaslangic = Guncelleme-Kontrol-Cekirdek
'~if ($guncelSonucBaslangic.Durum -eq 'yeni') {
'~  $null = Zorunlu-Guncelleme-Penceresi $guncelSonucBaslangic.Bilgi
'~  # buraya gelindiyse kişi 'Çıkış'a bastı: programı kapat
'~  if ($St.Mag) { $null = [Api]::MagUninitialize() }
'~  exit
'~}
'~
'~# Application.Run: pencere gizlenince (tepsi) program kapanmaz
'~[Windows.Forms.Application]::Run($form)
'~$tek.ReleaseMutex()
'~if ($St.Yeniden -and $env:AIMPLUS_EXE) { Start-Process $env:AIMPLUS_EXE }
'~elseif ($St.Yeniden) { Start-Process wscript.exe -ArgumentList "`"$env:SELF`"" }
