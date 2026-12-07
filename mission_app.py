"""Native desktop UI; all network operations run outside Tk's UI thread."""
import os
import queue
import threading
import tkinter as tk
from datetime import datetime
from pathlib import Path
from tkinter import messagebox, ttk

from amf_client import AMFError
from check_login import LoginError
from desktop_runner import GameSession, run_loop
from mission_catalog import (EVENT_CATALOG, EVENT_CATEGORIES, EVENT_MODES, UI_CATEGORIES,
                             dropdown_reason, load_room_catalog, mission_label, unavailable_reason)
from mission28 import xp_to_next_level


class MissionApp:
    def __init__(self, root, connector=GameSession.connect, loop_runner=run_loop):
        self.root, self.connector, self.loop_runner = root, connector, loop_runner
        self.catalog = load_room_catalog() + EVENT_CATALOG
        self.game = None
        self.events = queue.Queue()
        self.stop_event = threading.Event()
        self.busy = self.running = self.closing = False
        self.selected_id = None
        self.last_log = None
        self.log_dir = Path(os.environ.get("LOCALAPPDATA", str(Path.home()))) / "NinjaSagaMissionRunner" / "logs"
        root.title("Ninja Saga · Mission Runner v3.4")
        root.geometry("1060x740")
        root.minsize(900, 650)
        root.configure(background="#101722")
        style = ttk.Style(root)
        style.theme_use("clam")
        style.configure("TFrame", background="#101722")
        style.configure("TLabel", background="#101722", foreground="#e5edf5", font=("Segoe UI", 10))
        style.configure("Title.TLabel", font=("Segoe UI", 22, "bold"))
        style.configure("Muted.TLabel", foreground="#a7b7ca")
        style.configure("TButton", padding=(14, 8), font=("Segoe UI", 10))
        style.configure("TCheckbutton", background="#101722", foreground="#e5edf5", padding=8)
        style.map("TCheckbutton", background=[("active", "#233246")])
        style.configure("Treeview", rowheight=30, font=("Segoe UI", 10))
        style.configure("Treeview.Heading", font=("Segoe UI", 10, "bold"))

        outer = ttk.Frame(root, padding=24)
        outer.pack(fill="both", expand=True)
        outer.columnconfigure(0, weight=1)
        outer.rowconfigure(6, weight=1)
        ttk.Label(outer, text="MISSION RUNNER", style="Title.TLabel").grid(row=0, column=0, sticky="w")
        ttk.Label(outer, text="Ninja Saga API · login, pilih mission atau event (Battle/Minigame), jalankan dan pantau hasil", style="Muted.TLabel").grid(row=1, column=0, sticky="w", pady=(2, 16))

        self.login_frame = ttk.Frame(outer)
        self.login_frame.grid(row=2, column=0, sticky="ew", pady=(0, 16))
        self.username, self.password = tk.StringVar(), tk.StringVar()
        ttk.Label(self.login_frame, text="Username / email").grid(row=0, column=0, sticky="w")
        ttk.Label(self.login_frame, text="Password").grid(row=0, column=1, sticky="w", padx=(12, 0))
        self.user_entry = ttk.Entry(self.login_frame, textvariable=self.username, width=28)
        self.user_entry.grid(row=1, column=0, sticky="ew")
        self.password_entry = ttk.Entry(self.login_frame, textvariable=self.password, show="*", width=28)
        self.password_entry.grid(row=1, column=1, sticky="ew", padx=12)
        self.login_button = ttk.Button(self.login_frame, text="Masuk", command=self.login)
        self.login_button.grid(row=1, column=2)
        self.password_entry.bind("<Return>", lambda event: self.login())
        ttk.Label(self.login_frame, text="Password dan token hanya digunakan di memori.", style="Muted.TLabel").grid(row=2, column=0, columnspan=3, sticky="w", pady=(7, 0))

        self.account_frame = ttk.Frame(outer)
        self.account_frame.grid(row=3, column=0, sticky="ew", pady=(0, 16))
        self.account_frame.columnconfigure(1, weight=1)
        self.character_choice = ttk.Combobox(self.account_frame, state="disabled", width=28)
        self.character_choice.grid(row=0, column=0, sticky="w")
        self.character_choice.bind("<<ComboboxSelected>>", self.change_character)
        self.profile_text = tk.StringVar(value="Belum masuk")
        ttk.Label(self.account_frame, textvariable=self.profile_text).grid(row=0, column=1, sticky="w", padx=14)
        self.logout_button = ttk.Button(self.account_frame, text="Keluar akun", command=self.logout)
        self.logout_button.grid(row=0, column=2)

        controls = ttk.Frame(outer)
        controls.grid(row=4, column=0, sticky="ew")
        controls.columnconfigure(2, weight=1)
        ttk.Label(controls, text="Kategori").grid(row=0, column=0, sticky="w", pady=(0, 5))
        self.event_mode_label = ttk.Label(controls, text="Jenis")
        self.event_mode_label.grid(row=0, column=1, sticky="w", padx=(14, 0), pady=(0, 5))
        self.target_label = ttk.Label(controls, text="Mission")
        self.target_label.grid(row=0, column=2, sticky="w", padx=(14, 0), pady=(0, 5))
        self.grade = tk.StringVar(value="C")
        self.grade_choice = ttk.Combobox(controls, values=UI_CATEGORIES, textvariable=self.grade, state="disabled", width=13)
        self.grade_choice.grid(row=1, column=0, sticky="w")
        self.grade_choice.bind("<<ComboboxSelected>>", lambda event: self.refresh_missions())
        self.event_mode = tk.StringVar(value="Battle")
        self.event_mode_choice = ttk.Combobox(controls, values=EVENT_MODES, textvariable=self.event_mode, state="disabled", width=10)
        self.event_mode_choice.grid(row=1, column=1, sticky="w", padx=(14, 0))
        self.event_mode_choice.bind("<<ComboboxSelected>>", lambda event: self.refresh_missions())
        self.event_mode_label.grid_remove()
        self.event_mode_choice.grid_remove()
        self.mission_text = tk.StringVar(value="Masuk untuk melihat mission")
        self.mission_button = ttk.Menubutton(controls, textvariable=self.mission_text)
        self.mission_button.grid(row=1, column=2, sticky="ew", padx=(14, 0))
        self.mission_menu = tk.Menu(self.mission_button, tearoff=False, font=("Segoe UI", 10))
        self.mission_button.configure(menu=self.mission_menu)
        self.reason = tk.StringVar(value="")
        ttk.Label(controls, textvariable=self.reason, style="Muted.TLabel", wraplength=900).grid(row=2, column=0, columnspan=3, sticky="w", pady=(7, 0))

        loop_frame = ttk.Frame(outer)
        loop_frame.grid(row=5, column=0, sticky="ew", pady=16)
        loop_frame.columnconfigure(3, weight=1)
        self.mode = tk.StringVar(value="3")
        self.mode_buttons = []
        for i, (label, value) in enumerate((("Loop 3x", "3"), ("Loop 10x", "10"), ("Until Stop", "until"))):
            button = ttk.Checkbutton(loop_frame, text=label, variable=self.mode, onvalue=value, offvalue=value, command=self.update_controls)
            button.grid(row=0, column=i, sticky="w")
            self.mode_buttons.append(button)
        self.start_button = ttk.Button(loop_frame, text="▶  Start", command=self.start)
        self.start_button.grid(row=0, column=4, padx=8)
        self.stop_button = ttk.Button(loop_frame, text="■  Stop", command=self.request_stop)
        self.stop_button.grid(row=0, column=5)

        log_frame = ttk.Frame(outer)
        log_frame.grid(row=6, column=0, sticky="nsew")
        log_frame.rowconfigure(1, weight=1)
        log_frame.columnconfigure(0, weight=1)
        ttk.Label(log_frame, text="LOG PER CLEAR", font=("Segoe UI", 11, "bold")).grid(row=0, column=0, sticky="w", pady=(0, 8))
        columns = ("clear", "mission", "seconds", "xpGain", "goldGain", "level", "xpRemaining", "gold")
        self.table = ttk.Treeview(log_frame, columns=columns, show="headings", height=10)
        labels = ("Clear", "Mission", "Detik API", "+XP", "+Gold", "Level", "Sisa XP", "Saldo gold")
        widths = (50, 260, 95, 75, 75, 60, 100, 100)
        for name, label, width in zip(columns, labels, widths):
            self.table.heading(name, text=label)
            self.table.column(name, width=width, minwidth=45, anchor="w" if name == "mission" else "e", stretch=name == "mission")
        self.table.grid(row=1, column=0, sticky="nsew")
        scrollbar = ttk.Scrollbar(log_frame, orient="vertical", command=self.table.yview)
        scrollbar.grid(row=1, column=1, sticky="ns")
        self.table.configure(yscrollcommand=scrollbar.set)
        ttk.Label(log_frame, text="Detik API = simulasi battle sampai hasil/level dikonfirmasi server, di luar login. Saldo akhir diperiksa lagi saat loop selesai.", style="Muted.TLabel", wraplength=970).grid(row=2, column=0, sticky="w", pady=(8, 0))

        footer = ttk.Frame(outer)
        footer.grid(row=7, column=0, sticky="ew", pady=(16, 0))
        footer.columnconfigure(0, weight=1)
        self.status = tk.StringVar(value="Masukkan akun untuk mulai. Tidak ada mission yang berjalan otomatis.")
        ttk.Label(footer, textvariable=self.status, wraplength=760).grid(row=0, column=0, sticky="w")
        self.log_button = ttk.Button(footer, text="Buka folder log", command=self.open_logs)
        self.log_button.grid(row=0, column=1, padx=(10, 0))
        self.spinner = ttk.Progressbar(footer, mode="indeterminate")
        self.spinner.grid(row=1, column=0, columnspan=2, sticky="ew", pady=(10, 0))
        self.update_controls()
        self.poll_id = root.after(100, self.poll)
        root.protocol("WM_DELETE_WINDOW", self.close)
        self.user_entry.focus_set()

    def emit(self, kind, data):
        self.events.put((kind, data))

    def launch(self, operation, event):
        self.busy = True
        self.spinner.start(12)
        self.update_controls()

        def worker():
            try:
                self.emit(event, operation())
            except (AMFError, LoginError, ValueError) as error:
                self.emit("error", str(error))
            except OSError:
                self.emit("error", "Gagal mengakses koneksi atau file log. Periksa jaringan dan izin folder.")
            except Exception:
                self.emit("error", "Operasi gagal. Hasil yang belum pasti tidak dikirim ulang; masuk ulang untuk memeriksa profil.")
        self.worker = threading.Thread(target=worker, daemon=False)
        self.worker.start()

    def login(self):
        if self.busy:
            return
        username, password = self.username.get().strip(), self.password.get()
        if not username or not password:
            self.status.set("Isi username dan password terlebih dahulu.")
            return
        self.password.set("")
        self.status.set("Memeriksa login dan mengambil karakter…")
        self.launch(lambda: self.connector(username, password), "connected")

    def logout(self):
        if self.busy:
            return
        self.game = None
        self.selected_id = None
        self.login_frame.grid()
        self.profile_text.set("Belum masuk")
        self.character_choice.set("")
        self.mission_text.set("Masuk untuk melihat mission")
        self.status.set("Sesi lokal dibuang. Masuk untuk menjalankan mission.")
        self.update_controls()

    def change_character(self, event=None):
        if self.busy or not self.game:
            return
        row = self.game.characters[self.character_choice.current()]
        self.status.set("Mengambil profil karakter…")
        self.launch(lambda: self.game.load_character(str(row[0])), "profile")

    def render_profile(self):
        character = self.game.character
        remaining = xp_to_next_level(int(character["character_xp"]), character)
        progress = (("Sisa 0 XP · Level maksimum" if int(character["character_level"]) >= 100 else "Sisa 0 XP · Menunggu ujian") if remaining == 0 else
                    f"Sisa {remaining:,} XP ke Lv {int(character['character_level']) + 1}")
        self.profile_text.set(f"Lv {character['character_level']}   ·   {progress}   ·   Gold {int(character['character_gold']):,}")
        self.character_choice.configure(values=[f"{row[1]} · {row[0]}" for row in self.game.characters])
        for i, row in enumerate(self.game.characters):
            if str(row[0]) == str(character["character_id"]):
                self.character_choice.current(i)
                break
        self.refresh_missions()

    def refresh_missions(self):
        if not self.game:
            return
        is_event = self.grade.get() in EVENT_CATEGORIES
        if is_event:
            self.event_mode_label.grid()
            self.event_mode_choice.grid()
            self.target_label.configure(text="Target / Boss" if self.event_mode.get() == "Battle" else "Minigame")
            rows = [row for row in self.catalog
                    if row["grade"] == self.grade.get() and row.get("kind") == self.event_mode.get().lower()]
        else:
            self.event_mode_label.grid_remove()
            self.event_mode_choice.grid_remove()
            self.target_label.configure(text="Mission")
            rows = [row for row in self.catalog if row["grade"] == self.grade.get()]
        self.mission_menu.delete(0, "end")
        available = []
        for row in rows:
            reason = dropdown_reason(row, self.game.character, self.game.extra)
            label = mission_label(row) + (f"  — {reason}" if reason else "")
            self.mission_menu.add_command(label=label, state="disabled" if reason else "normal",
                                          command=lambda item=row: self.choose_mission(item))
            if not reason:
                available.append(row)
        selected = next((row for row in available if row["id"] == self.selected_id), None)
        if selected is None:
            selected = next((row for row in available
                             if not unavailable_reason(row, self.game.character, self.game.extra)),
                            next(iter(available), None))
        self.selected_id = selected["id"] if selected else None
        empty_text = "Event ini belum tersedia" if is_event else "Belum ada mission yang sesuai level pada grade ini"
        self.mission_text.set(mission_label(selected) if selected else empty_text)
        self.update_controls()

    def choose_mission(self, mission):
        if self.busy or dropdown_reason(mission, self.game.character, self.game.extra):
            return
        self.selected_id = mission["id"]
        self.mission_text.set(mission_label(mission))
        self.update_controls()

    def update_controls(self):
        connected = self.game is not None
        idle = connected and not self.busy
        for widget in (self.user_entry, self.password_entry, self.login_button):
            widget.configure(state="disabled" if self.busy else "normal")
        self.character_choice.configure(state="readonly" if idle else "disabled")
        self.grade_choice.configure(state="readonly" if idle else "disabled")
        self.event_mode_choice.configure(state="readonly" if idle and self.grade.get() in EVENT_CATEGORIES else "disabled")
        self.mission_button.configure(state="normal" if idle else "disabled")
        self.logout_button.configure(state="normal" if idle else "disabled")
        for button in self.mode_buttons:
            button.configure(state="normal" if idle else "disabled")
        selected = next((row for row in self.catalog if row["id"] == self.selected_id), None)
        execution_reason = unavailable_reason(selected, self.game.character, self.game.extra) if selected and connected else "Pilih mission/event sesuai syarat."
        if connected and not self.game.usable:
            execution_reason = "Sesi perlu login ulang untuk memeriksa hasil terakhir"
        elif connected and self.mode.get() not in ("3", "10", "until"):
            execution_reason = "Pilih loop 3x, 10x, atau Until Stop"
        if connected:
            note = execution_reason + ". Start belum tersedia." if execution_reason else "Target terpilih siap dijalankan."
            if self.grade.get() in EVENT_CATEGORIES:
                key = f"{self.grade.get().lower()}_{self.event_mode.get().lower()}"
                ev_status = (self.game.extra.get("_event_status") or {}).get(key)
                prefix = "Event: "
                if isinstance(ev_status, dict) and "remain_heart" in ev_status:
                    prefix = f"Heart {ev_status.get('remain_heart')}/{ev_status.get('heart_max', 5)}"
                    if "key_number" in ev_status:
                        prefix += f" · Key {ev_status.get('key_number')}"
                    prefix += " · "
                self.reason.set(prefix + note)
            elif self.grade.get() in ("Chunin", "Jounin"):
                self.reason.set("Ujian mengikuti level, rank dan progres server; berhenti setelah satu tahap. " + note)
            else:
                self.reason.set("Item abu-abu menampilkan alasan tidak tersedia. Special/Daily/TP berhenti setelah satu clear. " + note)
        can_start = (idle and selected and not execution_reason
                     and self.mode.get() in ("3", "10", "until") and self.game.usable)
        self.start_button.configure(state="normal" if can_start else "disabled")
        self.stop_button.configure(state="normal" if self.running and not self.stop_event.is_set() else "disabled")

    def start(self):
        if (self.busy or not self.game or not self.game.usable or not self.selected_id
                or self.mode.get() not in ("3", "10", "until")):
            return
        mission = next(row for row in self.catalog if row["id"] == self.selected_id)
        if unavailable_reason(mission, self.game.character, self.game.extra):
            return
        self.stop_event.clear()
        self.running = True
        self.last_log = None
        count = None if self.mode.get() == "until" else int(self.mode.get())
        self.status.set("Memulai mission…")
        self.launch(lambda: self.loop_runner(self.game, mission, count, self.stop_event, self.emit, None), "finished")

    def request_stop(self):
        if not self.running:
            return
        self.stop_event.set()
        self.status.set("Stop pending — menunggu mission aktif selesai dan hasil terverifikasi…")
        self.update_controls()

    def open_logs(self):
        try:
            self.log_dir.mkdir(parents=True, exist_ok=True)
            os.startfile(self.log_dir)
        except OSError:
            messagebox.showerror("Folder log", f"Tidak dapat membuka folder. Lokasi: {self.log_dir}")

    def poll(self):
        try:
            while True:
                kind, data = self.events.get_nowait()
                if kind == "status":
                    self.status.set("Stop pending — " + data if self.stop_event.is_set() else data)
                elif kind == "clear":
                    rewards = data.get("rewards") or []
                    mission_cell = f"{data['name']} ({', '.join(rewards)})" if rewards else data["name"]
                    self.table.insert("", "end", values=(data["clear"], mission_cell, f"{data['clearSeconds']:.3f}",
                        data["xpGained"], data["goldGained"], data["level"], f"{data.get('xpRemaining', xp_to_next_level(data['xp'])):,}", f"{data['gold']:,}"))
                    self.table.yview_moveto(1)
                    self.render_profile()
                elif kind in ("connected", "profile", "finished", "error"):
                    self.busy = self.running = False
                    self.spinner.stop()
                    if kind == "connected":
                        self.game = data
                        self.login_frame.grid_remove()
                        self.render_profile()
                        self.status.set("Berhasil masuk. Pilih kategori, mission/event, dan jumlah loop.")
                    elif kind == "profile":
                        self.render_profile()
                        self.status.set("Profil karakter sudah diperbarui.")
                    elif kind == "finished":
                        self.render_profile()
                        action = "Dihentikan" if data["stopped"] else "Selesai"
                        reason_note = f" ({data['stopReason']})" if data.get("stopReason") else ""
                        suffix = f" Log: {data['logPath']}" if data.get("logPath") else ""
                        self.status.set(f"{action}: {data['completed']} clear terverifikasi{reason_note}.{suffix}")
                    else:
                        self.status.set("Berhenti: " + data)
                        self.login_frame.grid()
                    self.update_controls()
                    if self.closing:
                        self.root.destroy()
                        return
        except queue.Empty:
            pass
        except Exception:
            self.stop_event.set()
            self.status.set("Pembaruan tampilan gagal; Stop diminta. Tunggu hasil mission lalu masuk ulang.")
            if not self.busy:
                self.game = None
                self.selected_id = None
                self.login_frame.grid()
                self.update_controls()
        finally:
            try:
                if self.root.winfo_exists():
                    self.poll_id = self.root.after(100, self.poll)
            except tk.TclError:
                pass

    def close(self):
        if self.busy:
            self.closing = True
            if self.running:
                self.request_stop()
            else:
                self.status.set("Menunggu operasi aktif selesai sebelum menutup…")
        else:
            self.root.destroy()


if __name__ == "__main__":
    root = tk.Tk()
    MissionApp(root)
    root.mainloop()
