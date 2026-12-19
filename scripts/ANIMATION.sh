#!/usr/bin/env bash
# ANIMATION.sh - Module d'animation tactique EBrigade OS V2 (MintSCRIPTS)
#
# Utilisation directe :  ./ANIMATION.sh [options]
#   --demo            séquence complète (défaut)
#   --radar           balayage radar seul
#   --fade "texte"    fade-in puis fade-out d'un texte
#   --banner          bannière EBrigade OS V2
#   --alert "texte"   message d'alerte
#   --stealth         mode furtif : sans pause, sans couleur, sans bip
#   --tactical        mode ultra-tactique : bips sonores
#   --no-color        désactive les couleurs (NO_COLOR respecté aussi)
#   -h, --help        aide
#
# Utilisation en module :  source ANIMATION.sh
#   puis : anim_init [stealth] [tactical] ; anim_radar ; anim_fade_in "txt" ;
#          anim_fade_out "txt" ; anim_typewriter "txt" ; anim_banner ; anim_alert "txt"
#   Aucun effet de bord au chargement (pas de set -e, pas de trap).

ANIM_VERSION="2.0"
ANIM_STEALTH="${ANIM_STEALTH:-0}"
ANIM_BEEP="${ANIM_BEEP:-0}"
ANIM_COLOR="${ANIM_COLOR:-1}"

_anim_is_tty(){ [[ -t 1 ]]; }
_anim_has_awk(){ command -v awk &>/dev/null; }

anim_colors(){
  if (( ANIM_COLOR )) && [[ -z "${NO_COLOR:-}" ]] && ! (( ANIM_STEALTH )) && _anim_is_tty; then
    A_G=$'\e[32m'; A_DG=$'\e[2;32m'; A_BG=$'\e[1;92m'; A_R=$'\e[1;31m'; A_0=$'\e[0m'
  else A_G=""; A_DG=""; A_BG=""; A_R=""; A_0=""; fi
}

anim_init(){
  local a
  for a in "$@"; do
    case "$a" in
      stealth)  ANIM_STEALTH=1 ;;
      tactical) ANIM_BEEP=1 ;;
      nocolor)  ANIM_COLOR=0 ;;
    esac
  done
  (( ANIM_STEALTH )) && ANIM_BEEP=0
  anim_colors
}

anim_cleanup(){ _anim_is_tty && printf '\e[?25h%s' "${A_0:-}" || true; }

_anim_sleep(){ (( ANIM_STEALTH )) || sleep "$1"; }
_anim_beep(){ if (( ANIM_BEEP )) && ! (( ANIM_STEALTH )) && _anim_is_tty; then printf '\a'; fi; return 0; }
_anim_animated(){ _anim_is_tty && ! (( ANIM_STEALTH )); }

# --- Radar : balayage circulaire avec traînée et échos ---
_anim_radar_frame(){
  awk -v deg="$1" -v R="$2" -v g="$A_G" -v dg="$A_DG" -v bg="$A_BG" -v r="$A_R" -v z="$A_0" '
  BEGIN{
    pi=atan2(0,-1); nb=3
    bx[1]=R*0.55; by[1]=R*0.35; bx[2]=-R*0.60; by[2]=-R*0.30; bx[3]=R*0.15; by[3]=-R*0.70
    for(y=-R;y<=R;y++){
      line=""
      for(x=-2*R;x<=2*R;x++){
        fx=x/2; d=sqrt(fx*fx+y*y); c=" "
        if(d<=R+0.4){
          a=atan2(-y,fx)*180/pi; if(a<0)a+=360
          diff=deg-a; if(diff<0)diff+=360
          if(d>=R-0.5) c=dg "·" z
          else if(d<0.6) c=g "+" z
          else if(diff<4) c=bg "█" z
          else if(diff<30) c=g "▓" z
          else if(diff<60) c=dg "░" z
          else if(int(fx*2+0.5)%2==0 && int(y)%2==0 && (int(d+0.5)%2==0)) c=dg "·" z
        }
        for(i=1;i<=nb;i++){
          ex=int(bx[i]*2+(bx[i]>=0?0.5:-0.5)); ey=int(by[i]+(by[i]>=0?0.5:-0.5))
          if(x==ex && -y==ey){
            a2=atan2(by[i],bx[i])*180/pi; if(a2<0)a2+=360
            df=deg-a2; if(df<0)df+=360
            if(df<90) c=r "◉" z
          }
        }
        line=line c
      }
      print line
    }
  }'
}
anim_radar(){
  local R="${1:-6}" step=12 deg lines=$((2*${1:-6}+1))
  if ! _anim_animated || ! _anim_has_awk; then echo "[RADAR] balayage... terminé"; return 0; fi
  anim_colors; printf '\e[?25l'
  for ((deg=0; deg<360*2; deg+=step)); do
    _anim_radar_frame $((deg%360)) "$R"
    printf '%s  SCAN %3d°  [%02d%%]%s\n' "$A_G" $((deg%360)) $((deg*100/720)) "$A_0"
    (( deg+step < 720 )) && printf '\e[%dA' $((lines+1))
    _anim_sleep 0.05
  done
  printf '\e[?25h'; _anim_beep
}

# --- Fades ASCII ---
anim_fade_in(){
  local text="$1" s
  if ! _anim_animated; then printf '%s\n' "$text"; return 0; fi
  for s in "2;30" 90 "2;32" 32 "1;92"; do printf '\r\e[%sm%s\e[0m' "$s" "$text"; _anim_sleep 0.12; done
  printf '\n'
}
anim_fade_out(){
  local text="$1" s
  _anim_animated || return 0
  for s in "1;92" 32 "2;32" 90 "2;30"; do printf '\r\e[%sm%s\e[0m' "$s" "$text"; _anim_sleep 0.12; done
  printf '\r\e[K'
}
anim_typewriter(){
  local t="$1" i
  if ! _anim_animated; then printf '%s\n' "$t"; return 0; fi
  for ((i=0;i<${#t};i++)); do printf '%s' "${t:i:1}"; _anim_sleep 0.02; done
  printf '\n'
}
anim_banner(){
  printf '%s' "$A_G"
  cat <<'EOF'
 ┌──────────────────────────────────┐
 │   E B R I G A D E   O S   V 2    │
 │        TACTICAL  INTERFACE       │
 └──────────────────────────────────┘
EOF
  printf '%s' "$A_0"
}
anim_alert(){ printf '%s[!] %s%s\n' "$A_R" "$1" "$A_0"; _anim_beep; }

anim_demo(){
  anim_banner
  anim_fade_in "Initialisation des modules..."
  anim_radar 6
  anim_typewriter "> Système en ligne. Tous les modules sont nominaux."
  (( ANIM_BEEP )) && anim_alert "Mode ultra-tactique actif"
  (( ANIM_STEALTH )) && echo "> Mode furtif actif."
  anim_fade_out "Fin de séquence"
  return 0
}

anim_usage(){ sed -n '2,/^$/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//; /^#$/d'; }

anim_main(){
  local action=demo arg="" opts=()
  while (( $# )); do
    case "$1" in
      --stealth)  opts+=(stealth) ;;
      --tactical) opts+=(tactical) ;;
      --no-color) opts+=(nocolor) ;;
      --demo)     action=demo ;;
      --radar)    action=radar ;;
      --banner)   action=banner ;;
      --fade)     action=fade;  arg="${2:-Transmission}"; (( $# > 1 )) && shift ;;
      --alert)    action=alert; arg="${2:-ALERTE}";       (( $# > 1 )) && shift ;;
      -h|--help)  anim_usage; return 0 ;;
      *) echo "Option inconnue : $1 (voir --help)" >&2; return 1 ;;
    esac
    shift
  done
  anim_init "${opts[@]}"
  trap anim_cleanup EXIT INT TERM
  case "$action" in
    demo)   anim_demo ;;
    radar)  anim_radar 6 ;;
    banner) anim_banner ;;
    fade)   anim_fade_in "$arg"; _anim_sleep 0.5; anim_fade_out "$arg" ;;
    alert)  anim_alert "$arg" ;;
  esac
}

anim_colors
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  set -Eeuo pipefail
  anim_main "$@"
fi
