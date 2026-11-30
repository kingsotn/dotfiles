# The Linux rig's screen.
#   rig      view and control the rig's screen (VNC through an SSH tunnel),
#            then press 1-9 to show that i3 workspace, q to stop
#   rig 8    show i3 workspace 8 on the rig

# Reads the display of the logged-in i3 session; it is :0 or :1 after a reboot.
_rig_x='E=/proc/$(pgrep -x -u $USER i3)/environ; export DISPLAY=$(tr "\0" "\n" < $E | sed -n "s/^DISPLAY=//p") XAUTHORITY=$(tr "\0" "\n" < $E | sed -n "s/^XAUTHORITY=//p");'

# One shared connection, so each workspace key does not open a new SSH session.
_rig_ssh() { ssh -o ControlMaster=auto -o ControlPath=~/.ssh/rig-%C -o ControlPersist=10m rig-admin "$@"; }

# Prints each workspace with its windows; the shown workspace is highlighted.
_rig_py='
import collections, json, subprocess
tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"]))
shown = next(w["name"] for w in json.loads(subprocess.check_output(["i3-msg", "-t", "get_workspaces"])) if w["visible"])
apps = collections.defaultdict(collections.Counter)
def walk(node, ws):
    if node.get("type") == "workspace":
        ws = node["name"]
        apps[ws]
    if node.get("window_properties"):
        apps[ws][node["window_properties"].get("class", "?")] += 1
    for child in node.get("nodes", []) + node.get("floating_nodes", []):
        walk(child, ws)
walk(tree, None)
for ws in sorted((w for w in apps if not w.startswith("__")), key=lambda w: int(w) if w.isdigit() else 99):
    names = ", ".join(c if n == 1 else f"{c} x{n}" for c, n in sorted(apps[ws].items())) or "(empty)"
    line = f" {ws:>2}  {names}"
    print(f"\033[7m{line:<60}\033[0m" if ws == shown else line)
'

_rig_show() {
  print -n "\e[H\e[2J"
  print "\e[1mrig\e[0m   press 1-9 to show a workspace, q to stop\n"
  _rig_ssh "$_rig_x ${1:+i3-msg -q workspace number $1;} python3 -" <<< "$_rig_py"
}

_rig_keys() {
  _rig_show
  local key
  while read -sk1 -u0 key && [[ $key != q ]]; do
    [[ $key == [1-9] ]] && _rig_show $key
  done
}

rig() {
  if [[ $1 == (help|-h|--help) ]]; then
    print "rig        open the rig's screen, then press 1-9 to show that workspace, q to stop"
    print "rig <n>    show workspace <n> (copies 0-3 are on 8, copies 4-7 on 6)"
    print "rig help   show this help"
    print "VNC password: rig. Do not switch away from a workspace while it renders."
    return
  fi
  if [[ -n $1 ]]; then
    _rig_ssh "$_rig_x i3-msg -q workspace number $1"
    return
  fi
  # q, Ctrl+C and a closed terminal all stop the server, the viewer and the SSH connection.
  trap _rig_stop EXIT
  trap 'return 130' INT HUP TERM
  # -bg returns once x11vnc listens, so the viewer does not connect too early.
  _rig_ssh "$_rig_x pgrep -x x11vnc || x11vnc -localhost -passwd rig -forever -shared -bg -o /tmp/x11vnc.log" >/dev/null || return
  # The tunnel is on the shared connection, so closing that connection also closes the tunnel.
  nc -z localhost 5901 2>/dev/null || _rig_ssh -O forward -L 5901:localhost:5900 || return
  open "vnc://:rig@localhost:5901"
  _rig_keys
}

_rig_stop() {
  osascript -e 'quit app "Screen Sharing"'
  _rig_ssh "pkill -x x11vnc"
  _rig_ssh -O exit 2>/dev/null
  print "rig: stopped the viewer, the VNC server and the SSH connection."
}
