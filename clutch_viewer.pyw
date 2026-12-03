"""Live MOZA R5 clutch calibration. Run with standard Windows Python 3."""
import ctypes as ct
from ctypes import wintypes as wt
import json
import os
from pathlib import Path
import time
import tkinter as tk
import uuid

CONFIG = Path(os.environ["LOCALAPPDATA"]) / "BeamNG/BeamNG.drive/current/settings/manual_realism/clutch.json"
DWORD, PTR = wt.DWORD, ct.c_void_p
PROFILE_LABELS = {
    "mustang_s650": "Mustang GT S650", "civic_si_fe1": "Civic Si FE1", "type_r_fl5": "Civic Type R FL5",
    "focus_st": "Focus ST", "fiesta_st": "Fiesta ST", "boxster_986": "Boxster S 986", "s2000": "S2000 AP1",
    "miata_nd": "MX-5 ND", "gr86": "GR86", "e36": "BMW E36", "e30": "BMW E30", "ae86": "Toyota AE86",
    "skyline_r34_gtr": "Skyline GT-R R34", "race": "Race clutch", "default": "Generic manual",
}


class GUID(ct.Structure):
    _fields_ = [("value", ct.c_ubyte * 16)]

    @classmethod
    def parse(cls, value):
        return cls.from_buffer_copy(uuid.UUID(value).bytes_le)

    def __str__(self):
        return str(uuid.UUID(bytes_le=bytes(self)))


class DeviceInfo(ct.Structure):
    _fields_ = [("size", DWORD), ("instance", GUID), ("product", GUID), ("type", DWORD),
                ("instance_name", wt.WCHAR * 260), ("product_name", wt.WCHAR * 260)]


class AxisInfo(ct.Structure):
    _fields_ = [("size", DWORD), ("guid", GUID), ("offset", DWORD), ("type", DWORD),
                ("flags", DWORD), ("name", wt.WCHAR * 260), ("ffmax", DWORD), ("ffres", DWORD),
                ("collection", wt.WORD), ("designator", wt.WORD), ("page", wt.WORD), ("usage", wt.WORD)]


class ObjectFormat(ct.Structure):
    _fields_ = [("guid", ct.POINTER(GUID)), ("offset", DWORD), ("type", DWORD), ("flags", DWORD)]


class DataFormat(ct.Structure):
    _fields_ = [("size", DWORD), ("object_size", DWORD), ("flags", DWORD), ("data_size", DWORD),
                ("count", DWORD), ("objects", ct.POINTER(ObjectFormat))]


def method(pointer, index, *argtypes):
    address = ct.cast(pointer, ct.POINTER(ct.POINTER(PTR))).contents[index]
    return ct.WINFUNCTYPE(wt.LONG, PTR, *argtypes)(address)


def check(code):
    if code < 0:
        raise OSError(f"DirectInput error 0x{code & 0xffffffff:08X}")


class R5:
    """Open the same first DirectInput slider BeamNG binds to the R5 clutch."""

    def __init__(self, hwnd):
        self.di, self.dev = PTR(), PTR()
        try:
            instance = ct.windll.kernel32.GetModuleHandleW
            instance.restype = PTR
            iid = GUID.parse("bf798031-483a-4da2-aa99-5d64ed369700")
            create = ct.windll.dinput8.DirectInput8Create
            create.argtypes = [PTR, DWORD, ct.POINTER(GUID), ct.POINTER(PTR), PTR]
            check(create(instance(None), 0x0800, ct.byref(iid), ct.byref(self.di), None))
            devices = []
            device_cb = ct.WINFUNCTYPE(wt.BOOL, ct.POINTER(DeviceInfo), PTR)

            @device_cb
            def device_cbk(info, _):
                d = info.contents
                if bytes(d.product)[:4] == bytes.fromhex("6e340400"):
                    devices.append(GUID.from_buffer_copy(bytes(d.instance)))
                    return 0
                return 1

            check(method(self.di, 4, DWORD, device_cb, PTR, DWORD)(self.di, 4, device_cbk, None, 1))
            if not devices:
                raise OSError("MOZA R5 disconnected")
            check(method(self.di, 3, ct.POINTER(GUID), ct.POINTER(PTR), PTR)(
                self.di, ct.byref(devices[0]), ct.byref(self.dev), None))
            axes = []
            obj_cb = ct.WINFUNCTYPE(wt.BOOL, ct.POINTER(AxisInfo), PTR)

            @obj_cb
            def axis_cb(info, _):
                a = info.contents
                if str(a.guid) == "a36d02e4-c9f3-11cf-bfc7-444553540000":
                    axes.append((a.offset, a.type, a.name, a.usage))
                return 1

            check(method(self.dev, 4, obj_cb, PTR, DWORD)(self.dev, axis_cb, None, 3))
            if not axes:
                raise OSError("R5 clutch slider unavailable")
            self.axes = sorted(axes)
            guid = GUID.parse("a36d02e4-c9f3-11cf-bfc7-444553540000")
            axis = ObjectFormat(ct.pointer(guid), 0, self.axes[0][1], 0)
            fmt = DataFormat(ct.sizeof(DataFormat), ct.sizeof(ObjectFormat), 1, 4, 1, ct.pointer(axis))
            check(method(self.dev, 11, ct.POINTER(DataFormat))(self.dev, ct.byref(fmt)))
            check(method(self.dev, 13, PTR, DWORD)(self.dev, hwnd, 2 | 8))
            # Range for this read-only DirectInput client. The wheel and BeamNG retain their own ranges.
            prop = (DWORD * 6)(24, 16, 0, 1, 0, 65535)
            check(method(self.dev, 6, PTR, PTR)(self.dev, 4, ct.byref(prop)))
            check(method(self.dev, 7)(self.dev))
        except Exception:
            self.close()
            raise

    def read(self):
        method(self.dev, 25)(self.dev)
        value = wt.LONG()
        code = method(self.dev, 9, DWORD, PTR)(self.dev, 4, ct.byref(value))
        if code < 0:
            check(method(self.dev, 7)(self.dev))
            check(method(self.dev, 9, DWORD, PTR)(self.dev, 4, ct.byref(value)))
        return min(1.0, max(0.0, value.value / 65535))

    def close(self):
        if self.dev:
            method(self.dev, 8)(self.dev)
            method(self.dev, 2)(self.dev)
            self.dev = None
        if self.di:
            method(self.di, 2)(self.di)
            self.di = None


def read_settings(path):
    if not path.exists():
        return {}
    with path.open(encoding="utf-8-sig") as handle:
        return json.load(handle)


def save_bite(path, pressed):
    if not 0.01 < pressed < 0.99:
        raise ValueError("The wheel is reporting an endpoint. Hold a spot where the gauge can still move both ways.")
    # About ten percent capacity is perceptible first grip. Keep a free zone at both ends.
    width = min(0.32, pressed * 0.9, (1 - pressed) * 3)
    first = 1 - pressed - 0.20 * width
    cfg = read_settings(path)
    cfg.update(releaseAtFirstGrip=first, releaseAtFullGrip=first+width, directPedal=True,
               pedalMidpoint=0.5, bitePedalReading=pressed, calibrationId=uuid.uuid4().hex)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + "." + cfg["calibrationId"] + ".tmp")
    try:
        tmp.write_text(json.dumps(cfg, indent=2) + "\n", encoding="utf8")
        os.replace(tmp, path)
    finally:
        tmp.unlink(missing_ok=True)
    return cfg


class Viewer:
    def __init__(self, root, path=CONFIG):
        self.root, self.path = root, path
        self.device, self.retry_after = None, 0
        self.last_report = None
        self.low, self.high, self.last = 1, 0, None
        self.last_ack = 0
        self.bg, self.fg = "#162025", "#eef5f3"
        root.title("Clutch bite point")
        root.configure(bg=self.bg)
        root.resizable(False, False)
        root.attributes("-topmost", True)
        body = tk.Frame(root, bg=self.bg, padx=20, pady=15)
        body.pack()
        def label(parent, text, size=10, color=None, **kwargs):
            return tk.Label(parent, text=text, bg=self.bg, fg=color or self.fg, font=("Segoe UI", size), **kwargs)
        head=tk.Frame(body,bg=self.bg)
        head.pack(fill="x")
        label(head,"Clutch pedal",17).pack(side="left")
        self.number=label(head,"—",17,"#7ce5bb")
        self.number.pack(side="right")
        self.bar=tk.Canvas(body,width=425,height=33,bg=self.bg,highlightthickness=0)
        self.bar.pack(pady=(8,0))
        axis=tk.Frame(body,bg=self.bg)
        axis.pack(fill="x")
        label(axis,"Released").pack(side="left")
        label(axis,"On the floor").pack(side="right")
        self.range=label(body,"",9,"#b3c3c2")
        self.range.pack(anchor="w",pady=(4,9))
        self.car = label(body, "Drive a manual car in BeamNG to see its grip range.", 10, wraplength=420, justify="left")
        self.car.pack(anchor="w", pady=(0,10))
        label(body,"Hold the pedal where you want every manual car to start pulling.",
              wraplength=420,justify="left").pack(anchor="w")
        self.button=tk.Button(body,text="Use this bite for every car",command=self.save,bg="#8be2c2",fg="#10241d",
                              activebackground="#a7f2d6",font=("Segoe UI",11,"bold"),padx=12,pady=5)
        self.button.pack(anchor="w",pady=(7,5))
        self.status=label(body,"",9,"#c7d6d4",wraplength=420,justify="left")
        self.status.pack(anchor="w")
        try:
            saved=read_settings(path)
        except (OSError,ValueError):
            saved={}
        self.mark, self.calibration_id = saved.get("bitePedalReading"), saved.get("calibrationId")
        if self.mark is not None:
            self.show_preference()
        self.root.protocol("WM_DELETE_WINDOW",self.close)
        self.root.after(80,self.tick)

    def show_preference(self):
        self.status.config(text=f"Gold mark · light pull in every car at {self.mark:.1%} pressed")

    def save(self):
        if not self.device:
            return
        try:
            pressed=self.device.read()
            cfg=save_bite(self.path,pressed)
        except (OSError, ValueError) as err:
            self.status.config(text=str(err))
            return
        self.mark, self.calibration_id = pressed, cfg["calibrationId"]
        self.show_preference()

    def tick(self):
        now=time.monotonic()
        if self.device is None and now>=self.retry_after:
            try:
                root_id=self.root.winfo_id()
                hwnd=ct.windll.user32.GetAncestor(root_id, 2) or root_id
                self.device=R5(hwnd)
                self.low,self.high=1,0
                self.root.after(120,self.tick)
                return
            except OSError:
                self.retry_after=now+1
        value=None
        if self.device is not None:
            try:
                value=self.device.read()
            except OSError:
                self.device.close()
                self.device=None
                self.retry_after=now+0.5
        self.button.config(state="normal" if value is not None else "disabled")
        self.number.config(text=f"{value:.1%}" if value is not None else "—")
        self.bar.delete("all")
        self.bar.create_rectangle(2,13,422,25,fill="#3a4b50",outline="")
        if value is None:
            self.range.config(text="Waiting for the MOZA R5")
        else:
            self.low,self.high=min(self.low,value),max(self.high,value)
            self.bar.create_rectangle(2,13,2+420*value,25,fill="#78d6b1",outline="")
            self.range.config(text=f"Range seen   {self.low:.1%} – {self.high:.1%}")
        if self.last_report:
            x1 = 2 + 420 * self.last_report["fullGripPedal"]
            x2 = 2 + 420 * self.last_report["firstGripPedal"]
            self.bar.create_rectangle(x1, 6, x2, 10, fill="#8ac8ff", outline="")
        if self.mark is not None:
            x=2+420*self.mark
            self.bar.create_line(x,4,x,30,fill="#ffce72",width=3)
        if now-self.last_ack>=0.5:
            self.last_ack=now
            try:
                ack=read_settings(self.path.parent.parent.parent/"temp"/"clutch_viewer_ack.json")
                if ack.get("id") == self.calibration_id and ack != self.last_report:
                    profile = PROFILE_LABELS.get(ack["profile"], ack["profile"])
                    if ack.get("personal"):
                        profile = "Your shared bite point"
                    first, full = ack["firstGripPedal"], ack["fullGripPedal"]
                    model = {"fr04": "Carbonworks F4", "bmw_e36": "BMW E36", "mate30": "BMW E30",
                             "estr34": "Skyline R34", "sunburst": "Hirochi Sunburst", "sunburst2": "Hirochi Sunburst"}.get(
                        ack["model"].lower(), ack["model"])
                    description = model if model == profile else f"{model} · {profile}"
                    self.car.config(text=f"Last manual car · {description}\n"
                                         f"Blue band · grip builds from {first:.1%} to {full:.1%} pressed.")
                    self.last_report = ack
            except (OSError,ValueError,TypeError,KeyError):
                pass
        self.root.after(35,self.tick)

    def close(self):
        if self.device:
            self.device.close()
        self.root.destroy()


if __name__=="__main__":
    root=tk.Tk()
    Viewer(root)
    root.mainloop()
