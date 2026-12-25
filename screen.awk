function logo(s){gsub(/ /,"  ",s);gsub(/#/,"██",s);print dim "│  " bright s dim "  │" reset}
function clean(s){gsub(/[^ -~]/,"",s);return substr(s,1,68)}
function line(s,c){printf "%s│ %s%-68s%s │%s\n",dim,c?c:green,clean(s),dim,reset}
function row(k,v){if(v!="")line(sprintf("%-12s%s",k,v))}
function rule(l,r,  i){printf "%s%s",dim,l;for(i=0;i<70;i++)printf "─";print r reset}
function bar(p,  i,s){s="[";for(i=1;i<=18;i++)s=s (i<=int(p*.18+.5)?"#":"-");return s sprintf("] %5.1f%%",p)}
function get(f, s){getline s < f;close(f);return s}
function val(s,k, a){if(!match(s,"\"" k "\":(\"[^\"]*\"|[0-9]+)"))return "";a=substr(s,RSTART+length(k)+3,RLENGTH-length(k)-3);gsub(/"/,"",a);return clean(a)}
function age(t){return t<60?t"s":t<3600?int(t/60)"m":t<86400?int(t/3600)"h":int(t/86400)"d"}
BEGIN{
 dim="\033[0;32m";green="\033[0;92m";bright="\033[1;92m";reset="\033[0m"
 while((getline s < "station.conf")>0){i=index(s,"=");cfg[substr(s,1,i-1)]=clean(substr(s,i+1))}
 while((getline s < "/etc/pistar-os-release")>0)if(s~/^Version: /)os=substr(s,10)
 while((getline s < "/proc/meminfo")>0){
 split(s,a);if(a[1]=="MemTotal:")total=a[2];if(a[1]=="MemAvailable:")avail=a[2]}
 while((getline s < "/etc/mmdvmhost/MMDVM-Host.ini")>0){
 if(s~/^\[/)section=substr(s,2,length(s)-2)
 if(s=="Enable=1" && section~/^(DMR|D-Star|System Fusion|NXDN|P25|FM|POCSAG)$/)modes=modes (modes?"  ":"") section}
 while((getline s < "/etc/mmdvmhost/MMDVM-Display.ini")>0)if(s~/^Display=(OLED|Nextion)$/)display=substr(s,9)
 n=split(get("/run/pistar/activity.json"),rec,/\},\{"id":/)
 for(i=n;i>0;i--){
 s=rec[i];stamp=val(s,"timestamp");gsub(/[-T:Z]/," ",stamp)
 if(stamp!="" && val(s,"callsign")!=""){
 elapsed=systime()-mktime(stamp)
 if(elapsed>=0 && elapsed<31536000){
 target=val(s,"target");if(target=="CQCQCQ" && val(s,"via")!="")target=val(s,"via")
 heard=val(s,"callsign")"  "val(s,"mode")"  "target"  "age(elapsed)" ago"
 if(val(s,"status")=="active" && elapsed<30)active=val(s,"mode")
 break}}}
}
$3=="inet"{split($4,a,"/");if($2=="tailscale0")ts=a[1];if($2~/^(eth|wlan)/)lan=a[1]}
$1=="SSID:"{sub(/^.*SSID: /,"");ssid=clean($0)}
$1=="signal:"{signal=$2" "$3}
$6=="/" || $6=="/data"{disk[$6]=bar(100*$3/$2) ($3<52429?sprintf("   %.1f MiB / %.1f GiB",$3/1024,$2/1048576):sprintf("   %.1f / %.1f GiB",$3/1048576,$2/1048576))}
$1=="1" && $3~/^\{"link":/{
 action=val($0,"action");if(action!="linking" && action!="linked")next
 if($2=="dmr-gateway/json" && val($0,"network")~/^BM_/)bm=val($0,"network")"  ("action")"
 if($2=="dstar-gateway/json")ref=val($0,"reflector")"  ("val($0,"reason")")"
 if($2=="p25-gateway/json")p=val($0,"talkgroup")
 if($2=="nxdn-gateway/json")nx=val($0,"talkgroup")
}
END{
 print "";rule("┌","┐")
 if(cfg["call"]=="N9NDF"){
 logo("#   #   ###   #   #  ####   #####")
 logo("##  #  #   #  ##  #  #   #  #    ")
 logo("##  #  #   #  ##  #  #   #  #    ")
 logo("# # #   ####  # # #  #   #  #### ")
 logo("#  ##      #  #  ##  #   #  #    ")
 logo("#  ##     #   #  ##  #   #  #    ")
 logo("#   #   ##    #   #  ####   #    ")
 }else line(cfg["call"],bright)
 line(cfg["location"]"  /  "cfg["grid"]"  /  "cfg["frequency"]"  /  DMR "cfg["dmr"])
 rule("├","┤")
 row("Board",get("/proc/device-tree/model"))
 row("System",(os?"Pi-Star "os"  /  ":"")"Alpine "get("/etc/alpine-release"))
 split(get("/proc/uptime"),u);split(get("/proc/loadavg"),l)
 temp=get("/sys/class/thermal/thermal_zone0/temp")
 row("CPU",(temp!=""?sprintf("%.1f F   ",temp*.0018+32):"")"Load  "l[1]"  "l[2]"  "l[3])
 if(total && avail)row("Memory",bar(100*(total-avail)/total) sprintf("   %.0f / %.0f MiB",(total-avail)/1024,total/1024))
 row("Root",disk["/"]);row("Data",disk["/data"])
 zone=cfg["zone"];if(zone~/^[A-Za-z_]+\/[A-Za-z_]+$/){
 cmd="TZ="zone" date \"+%a %b %d %Y  %H:%M:%S %Z\"";cmd | getline clock;close(cmd)
 row("Local",clock sprintf("   Up %dd %02dh %02dm",u[1]/86400,u[1]/3600%24,u[1]/60%60))}
 row("LAN",lan (ts?"    Tailscale  "ts:""));if(ssid)row("Wi-Fi",ssid"    "signal)
 rule("├","┤")
 row("Enabled",modes (display?"   /   "display" configured":""));row("Active",active)
 row("BM event",bm);row("D-Star log",ref)
 if(p || nx)row("TG events",(p?"P25  "p:"") (nx?"    NXDN  "nx:""))
 row("Last heard",heard)
 rule("└","┘");print bright "  Welcome back, " cfg["name"] "." reset "\n"
}
