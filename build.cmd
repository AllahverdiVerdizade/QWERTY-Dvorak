    // Native x64 INPUT union, with KEYBDINPUT at offset 8.
    [StructLayout(LayoutKind.Explicit,Size=40)]
    struct Input {
        [FieldOffset(0)] public uint type;
        [FieldOffset(8)] public ushort vk;
        [FieldOffset(10)] public ushort scan;
        [FieldOffset(12)] public uint flags;
    }
    static uint Lookup(uint scan,IntPtr layout) { return MapVirtualKeyExW(scan,1,layout); }
    static IntPtr Layout() {
        uint tid = GetWindowThreadProcessId(GetForegroundWindow(),IntPtr.Zero);
        return tid==0 ? IntPtr.Zero : GetKeyboardLayout(tid);
    }
    static bool Active() { return Shortcuts.Dvorak(Layout(),Lookup); }
    static bool Down(int key) { return GetAsyncKeyState(key)<0; }
    static bool Emit(int vk,bool up) {
        var input=new Input {type=1,vk=(ushort)vk,flags=up?2u:0u,
            scan=(ushort)MapVirtualKeyExW((uint)vk,0,Layout())};
        return SendInput(1,ref input,40)==1;
    }
    static IntPtr Hook(int code,IntPtr msg,IntPtr data) {
        if (code==0) {
            int vk=Marshal.ReadInt32(data), scan=Marshal.ReadInt32(data,4), flags=Marshal.ReadInt32(data,8);
            int target=keys.Decide(scan,vk,flags,Down,Active);
            bool sent=target!=0 && Emit(target,(flags&128)!=0);
            keys.Finish(scan,flags,target==0 || sent);
            if (sent) return new IntPtr(1);
        }
        return CallNextHookEx(hook,code,msg,data);
    }
    static Icon Badge(Color color) {
        using(var b=new Bitmap(32,32))
        using(var g=Graphics.FromImage(b))
        using(var font=new Font("Segoe UI",20,FontStyle.Bold,GraphicsUnit.Pixel)) {
            g.Clear(color);
            g.DrawString("D",font,Brushes.White,5,2);
            IntPtr h=b.GetHicon();
            try { using(var icon=Icon.FromHandle(h)) return (Icon)icon.Clone(); }
            finally { DestroyIcon(h); }
        }
    }
    [STAThread] static int Main(string[] args) {
        bool smoke=args.Length==1 && args[0]=="--smoke-test";
        bool first;
        using(var mutex=new Mutex(true,@"Local\DvorakShortcuts.DQ1",out first)) {
            if (!first) { if(smoke) return 2; MessageBox.Show("Dvorak Shortcuts is already running. Look for D in the tray."); return 2; }
            Application.EnableVisualStyles();
            using(var green=Badge(Color.Teal))
            using(var gray=Badge(Color.DimGray))
            using(var tray=new NotifyIcon())
            using(var menu=new ContextMenuStrip())
            using(var timer=new System.Windows.Forms.Timer()) {
                var on=new ToolStripMenuItem("Enable shortcuts") {Checked=true,CheckOnClick=true};
                var alt=new ToolStripMenuItem("Include left Alt and Ctrl+Alt") {CheckOnClick=true};
                menu.Items.Add(on);
                menu.Items.Add(alt);
                menu.Items.Add(new ToolStripSeparator());
                menu.Items.Add("Exit",null,delegate { Application.ExitThread(); });
                Action refresh=delegate {
                    bool active=keys.enabled && Active();
                    var icon=active?green:gray;
                    if (tray.Icon!=icon) tray.Icon=icon;
                    string status=!keys.enabled?"Paused":!active?"Waiting for US Dvorak":keys.alt?"Ctrl + left Alt enabled":"Ctrl enabled";
                    string title="Dvorak Shortcuts - "+status;
                    if (tray.Text!=title) tray.Text=title;
                };
                on.CheckedChanged+=delegate { keys.enabled=on.Checked; refresh(); };
                alt.CheckedChanged+=delegate { keys.alt=alt.Checked; refresh(); };
                tray.DoubleClick+=delegate { on.Checked=!on.Checked; };
                tray.ContextMenuStrip=menu;
                timer.Interval=600;
                timer.Tick+=delegate { refresh(); };
                if (!smoke) hook=SetWindowsHookExW(13,callback,GetModuleHandleW(IntPtr.Zero),0);
                if (!smoke && hook==IntPtr.Zero) {
                    MessageBox.Show("Could not start keyboard shortcuts. Windows error "+Marshal.GetLastWin32Error());
                    return 1;
                }
                try {
                    if (smoke) { on.Checked=false; timer.Tick+=delegate { Application.ExitThread(); }; }
                    refresh(); tray.Visible=true; timer.Start();
                    Application.Run();
                } finally {
                    timer.Stop(); if (!smoke) UnhookWindowsHookEx(hook);
                    foreach(byte vk in keys.held) if (vk!=0 && vk!=255) Emit(vk,true);
                    tray.Visible=false;
                }
                return 0;
            }
        }
    }
}

