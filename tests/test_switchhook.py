"""Tests for everything that doesn't need a screen or a real phone.

    dbus-run-session -- python3 -m unittest discover tests

(The private bus is what lets the call tests use the pretend phone.)
"""
import importlib.machinery
import importlib.util
import os
import pathlib
import subprocess
import sys
import tempfile
import unittest

import dbus

ROOT = pathlib.Path(__file__).resolve().parent.parent
config = tempfile.TemporaryDirectory()
os.environ["XDG_CONFIG_HOME"] = config.name   # never touch the real contacts and settings

loader = importlib.machinery.SourceFileLoader("switchhook", str(ROOT / "switchhook"))
app = importlib.util.module_from_spec(importlib.util.spec_from_loader("switchhook", loader))
loader.exec_module(app)

ALEX = "0491 570 006"


class Files(unittest.TestCase):
    def setUp(self):
        for path in pathlib.Path(config.name).rglob("*"):
            if path.is_file():
                path.unlink()
        app.phone_book_cache.update(mtime=None, contacts=[])

    def write_contacts(self, text):
        os.makedirs(app.CONFIG_DIR, exist_ok=True)
        pathlib.Path(app.CONTACTS_FILE).write_text(text)

    def test_contact_name_becomes_their_number(self):
        self.write_contacts(f"# a comment\nalex = {ALEX}\n")
        self.assertEqual(app.clean_number("Alex"), "0491570006")

    def test_tel_link(self):
        self.assertEqual(app.clean_number("tel:+61%20491-570-006;ext=1"), "+61491570006")

    def test_nonsense_is_refused(self):
        with self.assertRaises(app.PhoneError):
            app.clean_number("nobody I know")

    def test_caller_is_named_whatever_the_country_code(self):
        self.write_contacts(f"Alex = {ALEX}\n")
        self.assertEqual(app.caller_text({"LineIdentification": "+61491570006"}),
                         "Alex (+61491570006)")

    def test_heading_parts(self):
        person = "Alex (+61491570006)"
        self.assertEqual(app.name_only(person), "Alex")
        self.assertEqual(app.number_line("Calling", person), "Calling · +61491570006")
        self.assertEqual(app.name_only("0491570006"), "0491570006")
        self.assertEqual(app.number_line("Calling", "0491570006"), "Calling")

    def test_version_1_files_are_moved_in(self):
        old = pathlib.Path(config.name, "phone-contacts.txt")
        old.write_text(f"Alex = {ALEX}\n")
        app.move_old_files()
        self.assertFalse(old.exists())
        self.assertEqual(app.load_contacts(), {"alex": ALEX})

    def test_version_1_files_never_replace_newer_ones(self):
        self.write_contacts(f"Sam = {ALEX}\n")
        old = pathlib.Path(config.name, "phone-contacts.txt")
        old.write_text("Old = 0491 570 156\n")
        app.move_old_files()
        self.assertTrue(old.exists())
        self.assertEqual(list(app.load_contacts()), ["sam"])

    def test_contacts_from_the_phone(self):
        people = app.parse_vcards("BEGIN:VCARD\r\nFN:Sam Sample\r\nTEL;TYPE=HOME:0491 570 157\r\n"
                                  "TEL;TYPE=CELL:0491 570 156\r\nTEL;TYPE=FAX:1\r\nEND:VCARD\r\n")
        self.assertEqual(people, [{"name": "Sam Sample", "numbers": [["mobile", "0491 570 156"],
                                                                     ["home", "0491 570 157"]]}])


class Calls(unittest.TestCase):
    """The call buttons, against tests/fake_phone.py."""

    def phone(self, scene):
        fake = subprocess.Popen([sys.executable, str(ROOT / "tests" / "fake_phone.py"), scene],
                                stdout=subprocess.PIPE, text=True)
        self.assertEqual(fake.stdout.readline().strip(), "ready")

        def stop():
            fake.kill()
            fake.communicate()
        self.addCleanup(stop)
        return dbus.SessionBus()

    def states(self, bus):
        return sorted(str(props["State"]) for _path, props in app.calls(bus, app.find_phone(bus)))

    def test_no_phone(self):
        with self.assertRaises(app.PhoneError):
            app.find_phone(self.phone("none"))

    def test_dial_and_hang_up(self):
        bus = self.phone("idle")
        app.dial(bus, "0491570006")
        self.assertEqual(self.states(bus), ["dialing"])
        app.hangup_one(bus)
        self.assertEqual(self.states(bus), [])

    def test_answer(self):
        bus = self.phone("ringing")
        app.answer(bus)
        self.assertEqual(self.states(bus), ["active"])

    def test_hang_up_leaves_the_call_on_hold(self):
        bus = self.phone("two")
        app.hangup_one(bus)
        self.assertEqual(self.states(bus), ["held"])

    def test_merge(self):
        bus = self.phone("two")
        app.merge_calls(bus)
        self.assertEqual(self.states(bus), ["active", "active"])


if __name__ == "__main__":
    unittest.main()
