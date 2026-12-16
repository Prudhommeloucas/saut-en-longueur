#!/bin/bash
# Essai complet d'equipe.ps1 sur un faux dépôt à trois postes, sans rien envoyer sur GitHub.
#   bash outils/equipe/test.sh
racine=$(cd "${BASH_SOURCE[0]%/*}/../.." && pwd)
faux=$(mktemp -d)
trap 'rm -rf "$faux"' EXIT
echecs=0

verifie() { # nom, code attendu, texte attendu
	if [[ $code == "$2" && $sortie == *"$3"* ]]; then echo "ok   $1"; else
		echo "RATÉ $1 (code $code, attendu $2, « $3 »)"; echo "$sortie" | sed 's/^/     /'; echecs=$((echecs + 1))
	fi
}
equipe() { # poste, commande...
	local poste=$1; shift
	sortie=$(powershell -NoProfile -ExecutionPolicy Bypass -File "$faux/p$poste/outils/equipe/equipe.ps1" "$@" 2>&1); code=$?
}
hook() { sortie=$(printf '%s' "$3" | bash "$faux/p$1/outils/equipe/hook.sh" "$2" 2>&1); code=$?; }

mkdir -p "$faux/p1/Suivi/En cours" "$faux/p1/Suivi/Demandes" "$faux/p1/outils" "$faux/p1/src/client"
cd "$faux/p1" || exit 1
cp -r "$racine/outils/equipe" outils/equipe
printf '## Phase 1\n\n- [x] T-101 Plan (2026-12-01, P1)\n- [ ] T-102 Écran des animaux (commencé, P1, 2026-12-02)\n- [ ] T-103 Sons du saut\n- [ ] T-104 Boutique\n- [ ] T-105 Vitrine\n' >Suivi/Tâches.md
printf '| T-104 | Boutique | M | T-101, T-103 | Fini |\n' >'Déroulé du développement.md'
for n in 1 2 3; do printf 'Titulaire : Nom%s\n' $n >"Suivi/Poste $n.md"; done
printf 'CLAUDE.local.md\n' >.gitignore
echo code >src/client/Animaux.luau
git init -q -b master && git config user.name t && git config user.email t@t && git add -A && git commit -qm "[P1] début"
git init -q --bare -b master "$faux/distant.git"
git remote add origin "$faux/distant.git" && git push -q -u origin master
for n in 2 3; do git clone -q "$faux/distant.git" "$faux/p$n"; git -C "$faux/p$n" config user.name t; git -C "$faux/p$n" config user.email t@t; done
for n in 1 2 3; do echo "**Poste $n**" >"$faux/p$n/CLAUDE.local.md"; done

equipe 1 prendre T-102 -Touche 'src/client/Animaux.luau; src/client/Ecrans/' -Studio 'StarterGui.EcranAnimaux'
verifie "réserver une tâche libre" 0 "T-102 est réservée et envoyée"
equipe 2 prendre T-102 -Touche 'src/client/Autre.luau'
verifie "tâche déjà prise : avertissement" 2 "déjà prise par P1 Nom1"
equipe 2 prendre T-103 -Touche 'src/client/Ecrans/Son.luau'
verifie "fichier dans un dossier réservé : avertissement" 2 "T-102 de P1 Nom1 touche aussi : src/client/Ecrans/Son.luau"
equipe 2 prendre T-103 -Touche 'src/client/Son.luau' -Studio 'StarterGui.EcranAnimaux.Titre'
verifie "objet de Studio réservé : avertissement" 2 "StarterGui.EcranAnimaux.Titre"
equipe 2 prendre T-101 -Touche 'rien'
verifie "tâche déjà faite" 2 "T-101 est déjà faite"

equipe 1 assigner T-104 P3
verifie "assigner" 0 "T-104 est assignée à P3 Nom3"
equipe 3 etat
verifie "l'assigné le voit" 0 $'Assigné à toi, pas commencé\n- T-104 Boutique'
equipe 2 prendre T-104 -Touche 'src/client/Boutique.luau'
verifie "prendre la tâche assignée à un autre" 2 "T-104 est assignée à P3 Nom3"
equipe 3 prendre T-104 -Touche 'src/client/Boutique.luau'
verifie "l'assigné la prend, dépendance signalée" 0 "Dépendances pas terminées : T-103"
equipe 1 assigner T-104 P2
verifie "réassigner une tâche en cours : refusé" 2 "déjà en cours chez P3"
equipe 2 assigner T-101 P2
verifie "assigner une tâche faite : refusé" 2 "déjà faite"

equipe 2 ajouter "Écran pour les animaux rares"
verifie "tâche trop proche d'une autre" 2 "T-102"
equipe 2 ajouter "Caméra qui tremble" -Pour P1
verifie "ajouter hors plan et assigner" 0 "H-001 ajoutée : Caméra qui tremble, assignée à P1 Nom1"

# Course : P2 réserve T-103 entre la mise à jour et l'envoi de P3 (simulée par un hook git de commit chez P3).
printf '#!/bin/bash\n[[ -f "%s/course" ]] && exit 0\ntouch "%s/course"\nunset $(git rev-parse --local-env-vars)\npowershell -NoProfile -ExecutionPolicy Bypass -File "%s/p2/outils/equipe/equipe.ps1" prendre T-103 -Touche "src/client/Son.luau" >/dev/null\n' "$faux" "$faux" "$faux" >"$faux/p3/.git/hooks/post-commit"
chmod +x "$faux/p3/.git/hooks/post-commit"
echo "travail en cours" >>"$faux/p3/src/client/Animaux.luau"
equipe 3 prendre T-103 -Touche 'src/client/Bruit.luau'
verifie "deux personnes au même instant : une seule gagne" 2 "T-103 est déjà prise par P2 Nom2"
sortie=$(cd "$faux/p3" && git status --porcelain; git -C "$faux/p3" log origin/master..HEAD --oneline; ls "$faux/p3/.git" | grep rebase); code=0
[[ $sortie == " M src/client/Animaux.luau" ]] || code=1
verifie "le perdant garde son travail, sans conflit" 0 "Animaux.luau"

chemin() { printf '{"session_id":"s","tool_name":"Edit","tool_input":{"file_path":"%s"}}' "$(cygpath -w "$faux/p$1/$2" | sed 's/\\/\\\\/g')"; }
hook 2 session '{"session_id":"s"}'
verifie "début de session : tableau" 0 "T-102 · P1 Nom1 · en cours"
hook 2 outil "$(chemin 2 src/client/Animaux.luau)"
verifie "modifier un fichier réservé : question" 0 '"permissionDecision":"ask"'
hook 2 outil "$(chemin 2 src/client/Son.luau)"
verifie "modifier son propre fichier : silence" 0 ""
[[ -z $sortie ]] || { echo "RATÉ silence attendu : $sortie"; echecs=$((echecs + 1)); }
hook 2 outil "$(chemin 2 src/client/Nouveau.luau)"
verifie "fichier pas annoncé : rappel à Claude" 0 "n\\u0027est annoncé dans aucune réservation de P2"
hook 2 message '{"session_id":"s","prompt":"je fais la T102"}'
verifie "citer une tâche prise : avertissement visible" 0 '"systemMessage":"⚠ T-102 est déjà prise'
equipe 1 prendre H-001 -Touche 'src/client/Camera.luau'
verifie "prendre la tâche hors plan" 0 "H-001 est réservée"
echo 0 >"$faux/p2/.git/equipe/fetch"; sed -i '1s/.*/0/' "$faux/p2/.git/equipe/session-s.txt"
hook 2 message '{"session_id":"s","prompt":"bonjour"}'
verifie "nouvelle réservation d'un autre : annoncée en cours de session" 0 "Équipe, en cours : H-001 · P1 Nom1"

echo modif >>"$faux/p2/src/client/Animaux.luau"
equipe 2 verifier
verifie "vérifier avant d'envoyer" 2 "src/client/Animaux.luau : réservé par P1 Nom1 (T-102)"
git -C "$faux/p2" checkout -q -- src
equipe 2 terminer T-102
verifie "terminer la tâche d'un autre : refusé" 2 "réservation de P1"
equipe 1 terminer T-102 -Note "trois tailles"
verifie "terminer" 0 "T-102 cochée, réservation retirée"
sortie=$(cat "$faux/p1/Suivi/Tâches.md"; ls "$faux/p1/Suivi/En cours")
verifie "ligne cochée" 0 "- [x] T-102 Écran des animaux (commencé, P1, 2026-12-02) ($(date +%F), P1 ; trois tailles)"
git -C "$faux/p1" add -A && git -C "$faux/p1" commit -qm "[P1] T-102" && git -C "$faux/p1" push -q
equipe 2 etat
verifie "les autres voient la tâche finie" 0 "P1 : T-102 Écran des animaux"
equipe 2 prendre T-104 -Touche 'src/client/Boutique.luau' -Force
verifie "reprise avec accord" 0 "Passé outre"
sortie=$(cat "$faux/p2/Suivi/En cours/T-104.md")
verifie "la reprise garde les notes" 0 "Reprise de P3 Nom3"

echo; ((echecs == 0)) && echo "Tout passe." || echo "$echecs échec(s)."
exit $((echecs > 0))
