#!/usr/bin/env python3
"""A pretend phone for trying Switchhook without making real calls.

It offers PipeWire's telephony D-Bus service with one connected phone. Run it on a
private bus only (see demo.sh), never on your real session bus.

  fake_phone.py [idle|none|ringing|call|two]
"""
import sys

import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

ROOT = "/org/pipewire/Telephony"
AG = ROOT + "/ag1"
AG_IFACE = "org.pipewire.Telephony.AudioGateway1"
CALL_IFACE = "org.pipewire.Telephony.Call1"
MANAGER = "org.freedesktop.DBus.ObjectManager"
PROPERTIES = "org.freedesktop.DBus.Properties"

# Numbers Australia's regulator sets aside for films and TV, so they ring nobody.
ALEX, SAM, DENTIST = "0491570006", "0491570156", "0491570157"
STARTS = {"idle": [], "none": [], "ringing": [("incoming", ALEX)], "call": [("active", ALEX)],
          "two": [("active", ALEX), ("held", SAM)]}


class Phone(dbus.service.Object):
    def __init__(self, bus, scene):
        super().__init__(bus, AG)
        self.bus = bus
        self.volume = 11
        self.calls = {}
        self.made = 0
        for state, number in STARTS[scene]:
            self.add(state, number)

    def add(self, state, number):
        self.made += 1
        path = f"{AG}/call{self.made}"
        self.calls[path] = Call(self.bus, path, self, state, number)

    def change(self, old, new):
        for call in list(self.calls.values()):
            if call.state == old:
                call.state = new

    @dbus.service.method(MANAGER, out_signature="a{oa{sa{sv}}}")
    def GetManagedObjects(self):
        return {path: {CALL_IFACE: {"State": call.state, "LineIdentification": call.number,
                                    "Name": ""}} for path, call in self.calls.items()}

    @dbus.service.method(AG_IFACE, in_signature="s")
    def Dial(self, number):
        print("Dial", number, flush=True)
        self.change("active", "held")
        self.add("dialing", str(number))

    @dbus.service.method(AG_IFACE)
    def HangupAll(self):
        print("HangupAll", flush=True)
        for call in list(self.calls.values()):
            call.end()

    @dbus.service.method(AG_IFACE)
    def HoldAndAnswer(self):
        print("HoldAndAnswer", flush=True)
        self.change("active", "held")
        self.change("waiting", "active")
        self.change("incoming", "active")

    @dbus.service.method(AG_IFACE)
    def SwapCalls(self):
        print("SwapCalls", flush=True)
        for call in self.calls.values():
            call.state = {"active": "held", "held": "active"}.get(call.state, call.state)

    @dbus.service.method(AG_IFACE)
    def CreateMultiparty(self):
        print("CreateMultiparty", flush=True)
        self.change("held", "active")

    @dbus.service.method(AG_IFACE, in_signature="s")
    def SendTones(self, tones):
        print("SendTones", tones, flush=True)

    @dbus.service.method(PROPERTIES, in_signature="ss", out_signature="v")
    def Get(self, _interface, _name):
        return dbus.Byte(self.volume)

    @dbus.service.method(PROPERTIES, in_signature="ssv")
    def Set(self, _interface, _name, value):
        self.volume = int(value)
        print("Volume", self.volume, flush=True)


class Call(dbus.service.Object):
    def __init__(self, bus, path, phone, state, number):
        super().__init__(bus, path)
        self.path, self.phone, self.state, self.number = path, phone, state, number

    def end(self):
        del self.phone.calls[self.path]
        self.remove_from_connection()

    @dbus.service.method(CALL_IFACE)
    def Answer(self):
        print("Answer", flush=True)
        self.state = "active"

    @dbus.service.method(CALL_IFACE)
    def Hangup(self):
        print("Hangup", self.number, flush=True)
        self.end()


class Root(dbus.service.Object):
    def __init__(self, bus, scene):
        super().__init__(bus, ROOT)
        self.scene = scene

    @dbus.service.method(MANAGER, out_signature="a{oa{sa{sv}}}")
    def GetManagedObjects(self):
        return {} if self.scene == "none" else {dbus.ObjectPath(AG): {AG_IFACE: {}}}


def main():
    scene = sys.argv[1] if len(sys.argv) > 1 else "idle"
    DBusGMainLoop(set_as_default=True)
    bus = dbus.SessionBus()
    name = dbus.service.BusName("org.pipewire.Telephony", bus, do_not_queue=True)
    root, phone = Root(bus, scene), Phone(bus, scene)   # noqa: F841 - must stay alive
    print("ready", flush=True)
    GLib.MainLoop().run()


if __name__ == "__main__":
    main()
