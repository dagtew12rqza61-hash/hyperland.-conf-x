#!/usr/bin/env bash
set -Eeuo pipefail
L="${1:-auto}"; C="${2:-$HOME/.config}"
if [[ "$L" == auto ]]; then case "${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}" in uk*|uk_*) L=uk;; ru*|ru_*) L=ru;; *) L=en;; esac; fi
[[ "$L" =~ ^(ru|uk|en)$ ]] || { echo "Usage: hypr-simple-set-language [auto|ru|uk|en] [config-dir]" >&2; exit 2; }
python3 - "$L" "$C" <<'PY'
import json,pathlib,sys
l,r=sys.argv[1],pathlib.Path(sys.argv[2])
t={
"apps":["Приложения","Застосунки","Applications"],"term":["Терминал","Термінал","Terminal"],"files":["Файлы","Файли","Files"],
"shot":["Снимок области в буфер обмена","Знімок області в буфер обміну","Area screenshot to clipboard"],
"on":["Подключено","Підключено","Connected"],"off":["Нет сети","Немає мережі","Offline"],"mute":["Выкл.","Вимк.","Muted"],
"notify":["Уведомления","Сповіщення","Notifications"],"power":["Питание и выход","Живлення та вихід","Power and session"],
"title":["Уведомления","Сповіщення","Notifications"],"clear":["Очистить","Очистити","Clear"],"dnd":["Не беспокоить","Не турбувати","Do not disturb"],
"lock":["Блокировка","Блокування","Lock"],"sleep":["Сон","Сон","Suspend"],"logout":["Выйти","Вийти","Log out"],
"reboot":["Перезагрузка","Перезавантаження","Reboot"],"offpc":["Выключить","Вимкнути","Power off"],"prompt":["Питание","Живлення","Power"],"window":["Действия с активным окном","Дії з активним вікном","Actions for active window"]}
i={"ru":0,"uk":1,"en":2}[l]; v=lambda k:t[k][i]
p=r/"waybar/config"
if p.exists():
 d=json.loads(p.read_text(encoding="utf-8"))
 for module,key in [("custom/launcher","apps"),("custom/terminal","term"),("custom/files","files"),("custom/screenshot","shot"),("custom/notifications","notify"),("custom/power","power")]: d[module]["tooltip-format"]=v(key)
 d["network"]["format-ethernet"]="󰈀  "+v("on"); d["network"]["format-disconnected"]="󰖪  "+v("off"); d["pulseaudio"]["format-muted"]="󰝟  "+v("mute")
 p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
p=r/"waybar/dock.json"
if p.exists():
 d=json.loads(p.read_text(encoding="utf-8"))
 if "custom/window-menu" in d: d["custom/window-menu"]["tooltip-format"]=v("window")
 for module,key in [("custom/launcher","apps"),("custom/terminal","term"),("custom/files","files"),("custom/screenshot","shot"),("custom/notifications","notify"),("custom/power","power")]:
  if module in d: d[module]["tooltip-format"]=v(key)
 p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
p=r/"swaync/config.json"
if p.exists():
 d=json.loads(p.read_text(encoding="utf-8")); w=d.setdefault("widget-config",{})
 w["title"]={"text":v("title"),"clear-all-button":True,"button-text":v("clear")}; w["dnd"]={"text":v("dnd")}
 p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
p=r/"hypr/power-menu.sh"
if p.exists():
 s=f'''#!/usr/bin/env bash
set -euo pipefail
choice="$(printf '  {v("lock")}\\n  {v("sleep")}\\n󰍃  {v("logout")}\\n  {v("reboot")}\\n  {v("offpc")}' | wofi --dmenu --prompt '{v("prompt")}' --width 280)"
case "$choice" in
  *"{v("lock")}"*) hyprlock ;;
  *"{v("sleep")}"*) systemctl suspend ;;
  *"{v("logout")}"*) hyprctl dispatch exit ;;
  *"{v("reboot")}"*) systemctl reboot ;;
  *"{v("offpc")}"*) systemctl poweroff ;;
esac
'''
 p.write_text(s,encoding="utf-8"); p.chmod(0o755)
q=pathlib.Path.home()/".config/hypr-simple/language"; q.parent.mkdir(parents=True,exist_ok=True); q.write_text(l+"\n",encoding="utf-8")
print({"ru":"Язык интерфейса: русский","uk":"Мова інтерфейсу: українська","en":"Interface language: English"}[l])
PY
