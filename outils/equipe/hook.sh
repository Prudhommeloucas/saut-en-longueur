#!/bin/bash
# Filtre rapide devant equipe.ps1 (démarrer PowerShell prend une à deux secondes).
# Lancé par .claude/settings.json : hook.sh session | message | outil, avec le JSON du hook sur l'entrée.
# Il ne sait dire que « rien à signaler » ; toute vraie réponse vient d'equipe.ps1.

cd "${BASH_SOURCE[0]%/*}/../.." || exit 0
IFS= read -r -d '' json
etat=.git/equipe
printf -v maintenant '%(%s)T' -1

lancer() {
	printf '%s' "$json" | powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 "hook-$1"
}

# Le fichier $1 commence par une heure (secondes) : a-t-il moins de cinq minutes ?
recent() {
	local heure
	[[ -f $1 ]] && read -r heure <"$1" && [[ $heure =~ ^[0-9]+ ]] && ((maintenant - BASH_REMATCH[0] < 300))
}

# L'une des lignes du fichier $1 est-elle contenue dans le texte $2 ?
cite() {
	local nom
	while read -r nom; do [[ -n $nom && $2 == *"$nom"* ]] && return 0; done <"$1"
	return 1
}

motif='"(file_path|notebook_path)": *"([^"]+)"'
case $1 in
session) lancer session ;;
message)
	[[ $json =~ \"session_id\":\ *\"([^\"]+)\" ]] && vu="$etat/session-${BASH_REMATCH[1]}.txt"
	if [[ $json =~ [TtHh]-?[0-9]{3} ]] || ! recent "$vu"; then lancer message; fi
	;;
outil)
	# Les index (depot, miens, studio) sont écrits par equipe.ps1, relus par lui toutes les cinq minutes au plus tard.
	if ! recent "$etat/fetch" || [[ ! -f $etat/depot ]]; then
		lancer outil
	elif [[ $json =~ \"tool_name\":\ *\"mcp__ ]]; then
		cite "$etat/studio" "$json" && lancer outil
	elif [[ $json =~ $motif ]]; then
		chemin=${BASH_REMATCH[2]}
		if cite "$etat/depot" "$chemin"; then
			lancer outil
		elif [[ $chemin =~ [\\/](src|assets)[\\/] ]] && ! cite "$etat/miens" "$chemin" && ! cite "$etat/ok" "$chemin"; then
			# Pas annoncé par moi : le rappeler une fois par fichier, pas à chaque modification.
			lancer outil
			printf '%s\n' "$chemin" >>"$etat/ok"
		fi
	fi
	;;
esac
exit 0
