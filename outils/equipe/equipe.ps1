<#
Suivi de l'équipe : qui fait quoi, assignations, avertissements. Voir « Équipe/Travailler à plusieurs.md ».

  powershell -NoProfile -ExecutionPolicy Bypass -File outils/equipe/equipe.ps1 <commande>

  etat                                   tableau : en cours, à faire, assigné, terminé récemment, demandes
  chercher "mots"                        tâches qui ressemblent (en cours, à faire, faites)
  ajouter "titre" [-Pour P3]             crée une tâche hors plan H-0xx et l'envoie
  assigner T-802 P2                      assigne une tâche et l'envoie (« personne » pour la rendre libre)
  prendre T-802 -Touche "a; b" [-Studio "X; Y"] [-Notes "..."]
                                         vérifie, réserve et envoie (code 2 = avertissement, rien n'est fait)
  verifier ["a; b"]                      mes fichiers modifiés empiètent-ils sur une réservation ?
  terminer T-802 [-Note "..."]           coche la tâche et retire la réservation (sans commit)

-Force passe outre un avertissement : seulement après l'accord de l'équipier.
-Signature ajoute une ligne à la fin du message de commit.
Les commandes hook-session, hook-message et hook-outil sont lancées par .claude/settings.json.

Ce fichier est en UTF-8 avec BOM : Windows PowerShell 5.1 lit mal les accents sans lui.
#>
param(
	[Parameter(Position = 0)][string]$Commande = 'etat',
	[Parameter(Position = 1)][string]$Cible = '',
	[Parameter(Position = 2)][string]$Qui = '',
	[string]$Pour = '',
	[string]$Touche = '',
	[string]$Studio = '',
	[string]$Notes = '',
	[string]$Note = '',
	[string]$Signature = '',
	[switch]$Force
)

$ErrorActionPreference = 'Stop'
$Racine = Split-Path (Split-Path $PSScriptRoot)
$Utf8 = New-Object Text.UTF8Encoding $false
$Aujourdhui = Get-Date -Format 'yyyy-MM-dd'
$FichierTaches = 'Suivi/Tâches.md'
$DossierEnCours = 'Suivi/En cours'
$AgeMaxFetch = 300 # secondes entre deux « git fetch » lancés par les hooks
$JoursSansNouvelle = 7

# Touchés par presque toutes les tâches : des ajouts courts, jamais réservés.
$Communs = @(
	'src/shared/Remotes.luau', 'src/server/init.server.luau', 'src/client/init.client.luau',
	'src/shared/Config/Textes.luau', 'Réalisation/Contrats.md', 'Suivi/*'
)

# ---------------------------------------------------------------- sorties et git

function Write-Sortie([string]$Texte) {
	$octets = $Utf8.GetBytes($Texte + "`n")
	$flux = [Console]::OpenStandardOutput()
	$flux.Write($octets, 0, $octets.Length)
	$flux.Flush()
}

function Stop-Avec([string]$Texte, [int]$Code) {
	Write-Sortie $Texte
	exit $Code
}

function Invoke-Git([string[]]$Arguments, [int]$Secondes = 60) {
	$infos = New-Object Diagnostics.ProcessStartInfo
	$infos.FileName = 'git'
	$infos.Arguments = (@('-c', 'core.quotepath=false') + $Arguments | ForEach-Object { '"' + $_ + '"' }) -join ' '
	$infos.WorkingDirectory = $Racine
	$infos.UseShellExecute = $false
	$infos.CreateNoWindow = $true
	$infos.RedirectStandardOutput = $true
	$infos.RedirectStandardError = $true
	$infos.StandardOutputEncoding = $Utf8
	$infos.StandardErrorEncoding = $Utf8
	$infos.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'
	$infos.EnvironmentVariables['GIT_EDITOR'] = 'true'
	$processus = [Diagnostics.Process]::Start($infos)
	$sortie = $processus.StandardOutput.ReadToEndAsync()
	$erreur = $processus.StandardError.ReadToEndAsync()
	if (-not $processus.WaitForExit($Secondes * 1000)) {
		$processus.Kill()
		return @{ Ok = $false; Texte = ''; Erreur = "git $($Arguments[0]) : délai dépassé" }
	}
	return @{ Ok = ($processus.ExitCode -eq 0); Texte = $sortie.Result; Erreur = $erreur.Result.Trim() }
}

# Petits fichiers partagés avec hook.sh, hors git : fetch, ok, depot, miens, studio, session-*.txt.
function Get-DossierEtat {
	$dossier = "$Racine/.git/equipe"
	if (-not (Test-Path -LiteralPath $dossier)) { $null = New-Item -ItemType Directory -Force $dossier }
	return $dossier
}

# Fins de ligne Unix : bash garderait le retour chariot dans chaque nom.
function Write-Lignes([string]$Fichier, [string[]]$Lignes) {
	[IO.File]::WriteAllText($Fichier, (($Lignes | ForEach-Object { "$_`n" }) -join ''), $Utf8)
}

function Get-Secondes {
	return [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
}

# Note l'heure de la mise à jour et oublie les fichiers déjà vérifiés par hook.sh.
function Set-Frais {
	$dossier = Get-DossierEtat
	[IO.File]::WriteAllText("$dossier/fetch", "$(Get-Secondes)`n")
	[IO.File]::WriteAllText("$dossier/ok", '')
}

# Les hooks tournent souvent : on ne demande les nouveautés à GitHub que toutes les cinq minutes (même durée dans hook.sh).
function Update-Distant {
	$marque = "$(Get-DossierEtat)/fetch"
	if ((Test-Path -LiteralPath $marque) -and
		(Get-Secondes) - [long]"0$([IO.File]::ReadAllText($marque).Trim())" -lt $AgeMaxFetch) { return }
	Set-Frais
	$null = Invoke-Git @('fetch', '--quiet', 'origin', 'master') 8
}

# ---------------------------------------------------------------- lecture

function Get-Poste {
	$fichier = "$Racine/CLAUDE.local.md"
	if (-not (Test-Path -LiteralPath $fichier)) { return $null }
	if ([IO.File]::ReadAllText($fichier, $Utf8) -match 'Poste\s+(\d)') { return "P$($Matches[1])" }
	return $null
}

function Get-Prenom([string]$Poste) {
	$journal = "$Racine/Suivi/Poste $($Poste -replace '\D').md"
	if ((Test-Path -LiteralPath $journal) -and
		[IO.File]::ReadAllText($journal, $Utf8) -match '(?m)^Titulaire\s*:\s*([^\s(,]+)') { return $Matches[1] }
	return ''
}

function Get-Personne([string]$Poste) {
	return "$Poste $(Get-Prenom $Poste)".Trim()
}

function Get-Champ([string]$Texte, [string]$Nom) {
	if ($Texte -match "(?m)^${Nom}:[ \t]*([^\r\n]*)") { return $Matches[1].Trim() }
	return ''
}

function Get-Section([string]$Texte, [string]$Titre) {
	if ($Texte -match "(?ms)^## $([regex]::Escape($Titre))[^\n]*\n(.*?)(?=^## |\z)") { return $Matches[1] }
	return ''
}

# Noms entre accents graves de « Ce que la tâche touche ».
# `dossier/` (`A`, `B`) ne réserve que A et B ; `dossier/` seul réserve tout le dossier.
function Get-Elements([string]$Section) {
	$genre = 'depot'
	foreach ($ligne in $Section -split "`n") {
		if ($ligne -match '^\s*-\s*Studio') { $genre = 'studio' }
		elseif ($ligne -match '^\s*-\s') { $genre = 'depot' }
		$parent = ''
		$niveau = 0
		$fin = 0
		foreach ($trouve in [regex]::Matches($ligne, '`([^`]+)`')) {
			if ($parent) {
				# Toujours dans la parenthèse du parent ?
				$entre = $ligne.Substring($fin, $trouve.Index - $fin)
				$niveau += $entre.Split('(').Length - $entre.Split(')').Length
				if ($niveau -le 0) { $parent = '' }
			}
			$fin = $trouve.Index + $trouve.Length
			$nom = $trouve.Groups[1].Value.Trim()
			if (-not $parent -and $ligne.Substring($fin) -match '^\s*\(`') {
				$parent = $nom
				$niveau = 0
				continue
			}
			if ($parent) { $nom = if ($genre -eq 'studio') { "$parent.$nom" } else { $parent.TrimEnd('/') + "/$nom" } }
			@{ Genre = $genre; Nom = $nom }
		}
	}
}

# Réservations, tâches et demandes : ce que GitHub connaît (origin/master), plus mes propres réservations locales.
function Read-Equipe([string]$Moi) {
	$fichiers = @{}
	$lecture = Invoke-Git @('grep', '-z', '-e', '^', 'origin/master', '--', $DossierEnCours, $FichierTaches, 'Suivi/Demandes')
	foreach ($ligne in $lecture.Texte -split "`n") {
		$coupe = $ligne.IndexOf([char]0)
		if ($coupe -lt 0) { continue }
		$chemin = $ligne.Substring(0, $coupe) -replace '^origin/master:'
		if (-not $fichiers.ContainsKey($chemin)) { $fichiers[$chemin] = New-Object Text.StringBuilder }
		$null = $fichiers[$chemin].Append($ligne.Substring($coupe + 1).TrimEnd("`r")).Append("`n")
	}

	$textes = @{}
	foreach ($chemin in $fichiers.Keys) {
		if ($chemin -notlike "$DossierEnCours/*") { continue }
		$texte = $fichiers[$chemin].ToString()
		# Les miennes se lisent sur le disque : c'est là qu'elles changent d'abord.
		if ((Get-Champ $texte 'qui') -ne $Moi) { $textes[$chemin] = $texte }
	}
	if (Test-Path -LiteralPath "$Racine/$DossierEnCours") {
		foreach ($fichier in Get-ChildItem -LiteralPath "$Racine/$DossierEnCours" -Filter *.md) {
			$texte = [IO.File]::ReadAllText($fichier.FullName, $Utf8) -replace "`r"
			if ((Get-Champ $texte 'qui') -eq $Moi) { $textes["$DossierEnCours/$($fichier.Name)"] = $texte }
		}
	}

	$reservations = foreach ($chemin in $textes.Keys | Sort-Object) {
		$texte = $textes[$chemin]
		$nom = [IO.Path]::GetFileNameWithoutExtension($chemin)
		$auteur = Get-Champ $texte 'qui'
		$prenom = Get-Champ $texte 'prenom'
		$titre = (Get-Section $texte 'Tâche') -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 1
		$titre = "$titre".Trim() -replace '[`*]|\[\[|\]\]' -replace '^[TH]-\d+\s*'
		if ($titre.Length -gt 140) { $titre = $titre.Substring(0, 140).TrimEnd() + '…' }
		@{
			Chemin   = $chemin
			Nom      = $nom
			Id       = if ($nom -match '^[TH]-\d+$') { $nom } else { '' }
			Qui      = $auteur
			Prenom   = if ($prenom) { $prenom } else { Get-Prenom $auteur }
			Etat     = Get-Champ $texte 'etat'
			Debut    = Get-Champ $texte 'debut'
			Titre    = $titre
			Elements = @(Get-Elements (Get-Section $texte 'Ce que la tâche touche'))
		}
	}

	$taches = @()
	if ($fichiers.ContainsKey($FichierTaches)) { $taches = @(Read-Taches $fichiers[$FichierTaches].ToString()) }

	$demandes = foreach ($chemin in $fichiers.Keys | Sort-Object) {
		if ($chemin -notlike 'Suivi/Demandes/*') { continue }
		$texte = $fichiers[$chemin].ToString()
		if ((Get-Champ $texte 'etat') -ne 'ouverte' -or (Get-Champ $texte 'de') -eq $Moi) { continue }
		if ((Get-Champ $texte 'pour') -in $Moi, 'tous') { [IO.Path]::GetFileNameWithoutExtension($chemin) }
	}

	return @{ Reservations = @($reservations); Taches = $taches; Demandes = @($demandes) }
}

function Read-Taches([string]$Texte) {
	foreach ($ligne in $Texte -split "`r?`n") {
		if ($ligne -notmatch '^- \[([ xX])\] ([TH]-\d+)\s+(.*)$') { continue }
		$tache = @{ Id = $Matches[2]; Faite = ($Matches[1] -ne ' '); Reste = $Matches[3]; Pour = ''; Date = ''; Par = '' }
		$tache.Titre = ($tache.Reste -split ' \(')[0].Trim()
		if ($tache.Reste -match 'assignée : (P\d)') { $tache.Pour = $Matches[1] }
		foreach ($motif in '(?<d>\d{4}-\d\d-\d\d), (?<p>P\d)', '(?<p>P\d), (?<d>\d{4}-\d\d-\d\d)') {
			foreach ($trouve in [regex]::Matches($tache.Reste, $motif)) {
				if ($trouve.Groups['d'].Value -gt $tache.Date) {
					$tache.Date = $trouve.Groups['d'].Value
					$tache.Par = $trouve.Groups['p'].Value
				}
			}
		}
		$tache
	}
}

function Get-Tache($Equipe, [string]$Id) {
	$trouvees = @($Equipe.Taches | Where-Object { $_.Id -eq $Id } | Sort-Object { $_.Faite })
	if ($trouvees.Count) { return $trouvees[0] }
	return $null
}

# Dernier commit de l'auteur sur cette tâche, ou sur son fichier de réservation (parmi les 300 derniers).
function Get-Activite($Reservation) {
	if (-not $script:historique) {
		$script:historique = (Invoke-Git @('log', '-300', '--format=%x01%cs %s', '--name-only', 'origin/master')).Texte -split [char]1
	}
	foreach ($commit in $script:historique) {
		if ($commit.Contains("`n$($Reservation.Chemin)`n") -or
			($Reservation.Id -and $commit -match "^\S+ \[$($Reservation.Qui)\][^\n]*$($Reservation.Id)\b")) { return $commit.Substring(0, 10) }
	}
	return $Reservation.Debut
}

# ---------------------------------------------------------------- comparaisons

function Test-Commun([string]$Fichier) {
	foreach ($commun in $Communs) { if ($Fichier -like $commun) { return $true } }
	return $false
}

function Test-Recouvre([string]$Fichier, [string]$Nom) {
	$nomNet = $Nom.Replace('\', '/')
	if ($nomNet.Contains('*')) { return ($nomNet.Contains('/') -and $Fichier -like $nomNet) }
	$sansCasse = [StringComparison]::OrdinalIgnoreCase
	if ($nomNet.Contains('/') -and $Fichier.StartsWith($nomNet.TrimEnd('/') + '/', $sansCasse)) { return $true }
	if ($nomNet.EndsWith('/')) { return $false }
	foreach ($forme in $Fichier, ($Fichier -replace '\.[^./]+$')) {
		if ($forme -eq $nomNet -or $forme.EndsWith("/$nomNet", $sansCasse)) { return $true }
	}
	return $false
}

function Test-Reserve($Reservation, [string]$Fichier) {
	foreach ($element in $Reservation.Elements) {
		if ($element.Genre -eq 'depot' -and (Test-Recouvre $Fichier $element.Nom)) { return $true }
	}
	return $false
}

# Réservations des autres qui couvrent ce fichier, sauf si ma réservation le cite aussi (partage déjà accepté).
function Get-Conflits($Equipe, [string]$Moi, [string]$Fichier) {
	if (Test-Commun $Fichier) { return }
	$miennes = @($Equipe.Reservations | Where-Object { $_.Qui -eq $Moi -and (Test-Reserve $_ $Fichier) })
	if ($miennes.Count) { return }
	$Equipe.Reservations | Where-Object { $_.Qui -ne $Moi -and (Test-Reserve $_ $Fichier) }
}

# Ce que ma future réservation a en commun avec celle d'un autre.
function Get-Partages($Reservation, [string[]]$Depot, [string[]]$Objets) {
	$partages = foreach ($nom in $Depot) {
		if (Test-Commun $nom) { continue }
		foreach ($element in $Reservation.Elements) {
			if ($element.Genre -ne 'depot' -or (Test-Commun $element.Nom)) { continue }
			# Dans les deux sens : mon dossier peut contenir son fichier, et l'inverse.
			if ((Test-Recouvre $nom $element.Nom) -or ($element.Nom.Contains('/') -and (Test-Recouvre $element.Nom $nom))) { $nom }
		}
	}
	$partages = @($partages) + @(foreach ($objet in $Objets) {
			foreach ($element in $Reservation.Elements) {
				if ($element.Genre -ne 'studio') { continue }
				if ($objet -eq $element.Nom -or $objet.StartsWith("$($element.Nom).") -or $element.Nom.StartsWith("$objet.")) { $objet }
			}
		})
	$partages | Where-Object { $_ } | Select-Object -Unique
}

function Get-Mots([string]$Texte) {
	$vides = 'dans', 'avec', 'pour', 'sans', 'tous', 'toute', 'faire', 'refaire', 'ajouter', 'tache', 'zone', 'corriger',
		'correctif', 'nouveau', 'nouvelle', 'reste', 'faite', 'fait', 'plus', 'entre', 'leur', 'encore'
	$plat = -join ($Texte.ToLowerInvariant().Normalize('FormD').ToCharArray() |
			Where-Object { [Globalization.CharUnicodeInfo]::GetUnicodeCategory($_) -ne 'NonSpacingMark' })
	[regex]::Matches($plat, '[a-z]{4,}') | ForEach-Object { $_.Value -replace '[sx]$' } |
		Where-Object { $vides -notcontains $_ } | Select-Object -Unique
}

function Get-Ressemblances($Equipe, [string]$Texte) {
	$mots = @(Get-Mots $Texte)
	$candidats = @($Equipe.Reservations | ForEach-Object {
			@{ Cle = $_.Nom; Titre = "$($_.Nom) $($_.Titre)"; Ouverte = $true; Etat = "$($_.Etat), $(Get-Personne $_.Qui)" }
		})
	$candidats += @($Equipe.Taches | ForEach-Object {
			$etat = if ($_.Faite) { "faite le $($_.Date) par $($_.Par)" } elseif ($_.Pour) { "assignée à $(Get-Personne $_.Pour)" } else { 'à faire' }
			@{ Cle = $_.Id; Titre = "$($_.Id) $($_.Titre)"; Ouverte = -not $_.Faite; Etat = $etat }
		})
	$vues = @{}
	$resultats = foreach ($candidat in $candidats) {
		if ($vues[$candidat.Cle]) { continue }
		$partages = @(Get-Mots $candidat.Titre | Where-Object { $mots -contains $_ })
		if (-not $partages.Count) { continue }
		$vues[$candidat.Cle] = $true
		$candidat.Score = $partages.Count
		$candidat
	}
	$resultats | Sort-Object { -$_.Score }, { -not $_.Ouverte } | Select-Object -First 8
}

# Tâches citées dans « Dépend de » (Déroulé) qui ne sont pas cochées.
function Get-Dependances($Equipe, [string]$Id) {
	$plan = [IO.File]::ReadAllText("$Racine/Déroulé du développement.md", $Utf8)
	if ($plan -notmatch "(?m)^\| $Id \|(.*)$") { return }
	$cellules = $Matches[1] -split '\|'
	if ($cellules.Count -lt 4) { return }
	$depend = $cellules[2]
	$ids = @([regex]::Matches($depend, 'T-\d+') | ForEach-Object { $_.Value })
	foreach ($plage in [regex]::Matches($depend, 'T-(\d+) à T-(\d+)')) {
		$ids += [int]$plage.Groups[1].Value..[int]$plage.Groups[2].Value | ForEach-Object { "T-$_" }
	}
	foreach ($phase in [regex]::Matches($depend, 'Phase (\d)')) {
		$ids += $Equipe.Taches | Where-Object { $_.Id -like "T-$($phase.Groups[1].Value)??" } | ForEach-Object { $_.Id }
	}
	$ids | Select-Object -Unique | Where-Object {
		$tache = Get-Tache $Equipe $_
		$tache -and -not $tache.Faite
	}
}

# ---------------------------------------------------------------- textes

function Format-Reservation($Reservation, [string]$Moi) {
	$personne = if ($Reservation.Qui -eq $Moi) { "$($Reservation.Qui) (toi)" } else { "$($Reservation.Qui) $($Reservation.Prenom)" }
	return "$($Reservation.Nom) · $personne · $($Reservation.Etat)"
}

function Format-Etat($Equipe, [string]$Moi) {
	$lignes = New-Object Collections.Generic.List[string]
	$lignes.Add("# Suivi de l'équipe au $Aujourdhui" + $(if ($Moi) { " (poste $(Get-Personne $Moi))" }))

	$lignes.Add("`n## En cours (réservé)")
	if (-not $Equipe.Reservations.Count) { $lignes.Add('- rien') }
	foreach ($reservation in $Equipe.Reservations) {
		$activite = Get-Activite $reservation
		$texte = "- $(Format-Reservation $reservation $Moi) · dernière activité $activite"
		if ($activite -and ((Get-Date) - [datetime]$activite).Days -ge $JoursSansNouvelle) { $texte += ' (SANS NOUVELLE : finie ? en pause ?)' }
		$lignes.Add("$texte`n  $($reservation.Titre)")
	}

	$prises = @($Equipe.Reservations | ForEach-Object { $_.Id })
	$libres = @($Equipe.Taches | Where-Object { -not $_.Faite -and $prises -notcontains $_.Id })
	$pourMoi = @($libres | Where-Object { $Moi -and $_.Pour -eq $Moi })
	if ($pourMoi.Count) {
		$lignes.Add("`n## Assigné à toi, pas commencé")
		foreach ($tache in $pourMoi) { $lignes.Add("- $($tache.Id) $($tache.Titre)") }
	}

	$lignes.Add("`n## À faire")
	$autres = @($libres | Where-Object { -not $Moi -or $_.Pour -ne $Moi })
	if (-not $autres.Count) { $lignes.Add('- rien') }
	foreach ($tache in $autres | Select-Object -First 25) {
		$suite = if ($tache.Pour) { " → assignée à $(Get-Personne $tache.Pour)" } else { '' }
		$lignes.Add("- $($tache.Id) $($tache.Titre)$suite")
	}
	if ($autres.Count -gt 25) { $lignes.Add("- … et $($autres.Count - 25) autres dans $FichierTaches") }

	$limite = (Get-Date).AddDays(-7).ToString('yyyy-MM-dd')
	$faites = @($Equipe.Taches | Where-Object { $_.Faite -and $_.Date -ge $limite } | Sort-Object { $_.Date } -Descending)
	$lignes.Add("`n## Terminé depuis 7 jours")
	if (-not $faites.Count) { $lignes.Add('- rien') }
	foreach ($tache in $faites | Select-Object -First 15) { $lignes.Add("- $($tache.Date) $($tache.Par) : $($tache.Id) $($tache.Titre)") }
	if ($faites.Count -gt 15) { $lignes.Add("- … et $($faites.Count - 15) autres") }

	if ($Equipe.Demandes.Count) {
		$lignes.Add("`n## Demandes ouvertes pour toi ou pour tous")
		foreach ($demande in $Equipe.Demandes) { $lignes.Add("- $demande") }
	}
	return $lignes -join "`n"
}

# Ce qu'il faut rappeler à quelqu'un qui parle de cette tâche ($null s'il peut y aller).
function Get-Avertissement($Equipe, [string]$Moi, [string]$Id) {
	foreach ($reservation in $Equipe.Reservations | Where-Object { $_.Id -eq $Id -and $_.Qui -ne $Moi }) {
		return "$Id est déjà prise par $($reservation.Qui) $($reservation.Prenom) ($($reservation.Etat), dernière activité $(Get-Activite $reservation)) : $($reservation.Titre)"
	}
	$tache = Get-Tache $Equipe $Id
	if (-not $tache) { return $null }
	if ($tache.Faite) { return "$Id est déjà faite ($($tache.Date), $(Get-Personne $tache.Par)) : $($tache.Titre)" }
	if ($tache.Pour -and $tache.Pour -ne $Moi) { return "$Id est assignée à $(Get-Personne $tache.Pour) : $($tache.Titre)" }
	return $null
}

# ---------------------------------------------------------------- écriture

function Sync-Depot {
	if ((Invoke-Git @('branch', '--show-current')).Texte.Trim() -ne 'master') { Stop-Avec 'Le dépôt doit être sur la branche master.' 1 }
	$pull = Invoke-Git @('pull', '--rebase', '--autostash')
	if (-not $pull.Ok) { Stop-Avec "Mise à jour du dépôt impossible, rien n'a été fait :`n$($pull.Erreur)" 1 }
}

# Modifie, valide et envoie. Si un autre a envoyé au même moment : tout annuler, se remettre à jour, recommencer.
# $Action relit l'état à chaque essai et rend @{ Chemins; Message }, ou s'arrête par Stop-Avec avant d'écrire.
function Publish-Changement([scriptblock]$Action) {
	foreach ($essai in 1..3) {
		Sync-Depot
		$enAvance = (Invoke-Git @('rev-list', '--count', 'origin/master..HEAD')).Texte.Trim()
		if ($enAvance -ne '0') { Stop-Avec "$enAvance commit(s) locaux pas encore envoyés : les envoyer d'abord (git push), puis recommencer." 1 }
		$changement = & $Action
		$message = [IO.Path]::GetTempFileName()
		$corps = $changement.Message
		if ($Signature) { $corps += "`n`n$Signature" }
		[IO.File]::WriteAllText($message, $corps, $Utf8)
		$null = Invoke-Git (@('add', '--') + $changement.Chemins)
		$commit = Invoke-Git (@('commit', '--quiet', '-F', $message, '--') + $changement.Chemins)
		Remove-Item -LiteralPath $message
		$envoi = $commit
		if ($commit.Ok) {
			$envoi = Invoke-Git @('pull', '--rebase', '--autostash')
			if ($envoi.Ok) { $envoi = Invoke-Git @('push', '--quiet', 'origin', 'master') }
			else { $null = Invoke-Git @('rebase', '--abort') }
		}
		if ($envoi.Ok) { return }

		# Retirer seulement notre commit et nos fichiers ; le reste du dossier de travail ne bouge pas.
		if ($commit.Ok) { $null = Invoke-Git @('reset', '--quiet', '--soft', 'HEAD~1') }
		foreach ($chemin in $changement.Chemins) {
			$null = Invoke-Git @('reset', '--quiet', '--', $chemin)
			if ((Invoke-Git @('cat-file', '-e', "HEAD:$chemin")).Ok) { $null = Invoke-Git @('checkout', '--', $chemin) }
			else { Remove-Item -LiteralPath "$Racine/$chemin" -ErrorAction SilentlyContinue }
		}
		$derniere = $envoi.Erreur
	}
	Stop-Avec "Envoi impossible après trois essais, rien n'a été gardé :`n$derniere" 1
}

function Assert-TachesPropre {
	if ((Invoke-Git @('status', '--porcelain', '--', $FichierTaches)).Texte.Trim()) {
		Stop-Avec "$FichierTaches a des modifications locales : les envoyer d'abord, puis recommencer." 1
	}
}

function Edit-Taches([scriptblock]$Transformer) {
	$texte = [IO.File]::ReadAllText("$Racine/$FichierTaches", $Utf8)
	$finDeLigne = if ($texte.Contains("`r`n")) { "`r`n" } else { "`n" }
	$lignes = New-Object Collections.Generic.List[string]
	$lignes.AddRange([string[]]($texte.TrimEnd() -split "`r?`n"))
	& $Transformer $lignes
	[IO.File]::WriteAllText("$Racine/$FichierTaches", ($lignes -join $finDeLigne) + $finDeLigne, $Utf8)
}

function Find-Ligne($Lignes, [string]$Id) {
	for ($i = 0; $i -lt $Lignes.Count; $i++) { if ($Lignes[$i] -match "^- \[ \] $Id\s") { return $i } }
	return -1
}

# Ajoute une ligne à la fin de « Hors plan » (dernière partie du fichier) et rend son numéro.
function Add-HorsPlan([string]$Titre, [string]$Suite, [string]$Case) {
	Edit-Taches {
		param($lignes)
		$max = 0
		foreach ($ligne in $lignes) { if ($ligne -match '^- \[.\] H-(\d+)') { $max = [Math]::Max($max, [int]$Matches[1]) } }
		$script:numero = 'H-{0:000}' -f ($max + 1)
		if (-not ($lignes -match '^## Hors plan')) { $lignes.AddRange([string[]]@('', '## Hors plan', '')) }
		$lignes.Add("- [$Case] $script:numero $Titre$Suite")
	}
	return $script:numero
}

function Split-Liste([string]$Texte) {
	$Texte -split ';' | ForEach-Object { $_.Trim().Trim('`') } | Where-Object { $_ }
}

# ---------------------------------------------------------------- commandes

function Assert-Poste {
	$poste = Get-Poste
	if (-not $poste) { Stop-Avec 'CLAUDE.local.md manque : dérouler « Équipe/Première session.md » pour déclarer le poste.' 1 }
	return $poste
}

function Assert-Destinataire([string]$Poste) {
	if ($Poste -notmatch '^P[1-9]$' -or -not (Get-Prenom $Poste)) { Stop-Avec "Poste inconnu : « $Poste » (P1, P2 ou P3)." 1 }
}

function ConvertTo-Id([string]$Texte) {
	if ($Texte.Trim() -match '^([TtHh])-?(\d{3})$') { return "$($Matches[1].ToUpper())-$($Matches[2])" }
	return ''
}

function Invoke-Ajouter {
	$moi = Assert-Poste
	$titre = $Cible.Trim()
	if (-not $titre) { Stop-Avec 'Donner un titre : ajouter "Titre court" [-Pour P3]' 1 }
	$destinataire = $Pour.ToUpper()
	if ($destinataire) { Assert-Destinataire $destinataire }
	Assert-TachesPropre
	Publish-Changement {
		$equipe = Read-Equipe $moi
		$proches = @(Get-Ressemblances $equipe $titre | Where-Object { $_.Ouverte -and $_.Score -ge 2 })
		if ($proches.Count -and -not $Force) {
			Stop-Avec ("ATTENTION : une tâche proche existe déjà, rien n'a été créé.`n" +
				(($proches | ForEach-Object { "- $($_.Titre) ($($_.Etat))" }) -join "`n") +
				"`nSi c'est bien autre chose, recommencer avec -Force.") 2
		}
		$suite = if ($destinataire) { " (assignée : $destinataire par $moi, $Aujourdhui)" } else { '' }
		$script:nouvelle = Add-HorsPlan $titre $suite ' '
		@{ Chemins = @($FichierTaches); Message = "[$moi] $script:nouvelle ajoutée : $titre" }
	}
	Write-Sortie ("$script:nouvelle ajoutée : $titre" + $(if ($destinataire) { ", assignée à $(Get-Personne $destinataire)" }))
}

function Invoke-Assigner {
	$moi = Assert-Poste
	$id = ConvertTo-Id $Cible
	if (-not $id -or -not $Qui) { Stop-Avec 'Usage : assigner T-802 P2 (ou « personne »)' 1 }
	$liberer = $Qui -eq 'personne'
	$destinataire = $Qui.ToUpper()
	if (-not $liberer) { Assert-Destinataire $destinataire }
	Assert-TachesPropre
	Publish-Changement {
		$equipe = Read-Equipe $moi
		$tache = Get-Tache $equipe $id
		if (-not $tache) { Stop-Avec "$id n'existe pas dans $FichierTaches." 1 }
		if ($tache.Faite) { Stop-Avec "ATTENTION : $(Get-Avertissement $equipe $moi $id)" 2 }
		$prise = $equipe.Reservations | Where-Object { $_.Id -eq $id } | Select-Object -First 1
		if ($prise -and $prise.Qui -ne $destinataire) {
			Stop-Avec "ATTENTION : $id est déjà en cours chez $(Get-Personne $prise.Qui) ($($prise.Etat)). Rien n'a été changé : s'entendre avec cette personne." 2
		}
		if ($tache.Pour -and $tache.Pour -notin $moi, $destinataire -and -not $Force) {
			Stop-Avec "ATTENTION : $id est assignée à $(Get-Personne $tache.Pour). Rien n'a été changé ; -Force pour passer outre." 2
		}
		if ($tache.Pour -eq $destinataire -or ($liberer -and -not $tache.Pour)) { Stop-Avec "$id : rien à changer." 0 }
		Edit-Taches {
			param($lignes)
			$i = Find-Ligne $lignes $id
			$lignes[$i] = $lignes[$i] -replace ' \(assignée : [^)]*\)'
			if (-not $liberer) { $lignes[$i] += " (assignée : $destinataire par $moi, $Aujourdhui)" }
		}
		$resume = if ($liberer) { "$id rendue libre" } else { "$id assignée à $destinataire" }
		@{ Chemins = @($FichierTaches); Message = "[$moi] $resume" }
	}
	Write-Sortie $(if ($liberer) { "$id est de nouveau libre." } else { "$id est assignée à $(Get-Personne $destinataire), qui le verra à sa prochaine session." })
}

function Invoke-Prendre {
	$moi = Assert-Poste
	$id = ConvertTo-Id $Cible
	if (-not $id) { Stop-Avec 'Donner un numéro (T-802). Travail hors plan : le créer d''abord avec « ajouter "Titre" ».' 1 }
	$depot = @(Split-Liste $Touche)
	if (-not $depot.Count) { Stop-Avec 'Dire ce que la tâche va toucher : -Touche "src/client/A.luau; assets/plans/b.luau" (ou "rien").' 1 }
	$objets = @(Split-Liste $Studio)
	$chemin = "$DossierEnCours/$id.md"
	$script:infos = @()

	Publish-Changement {
		$equipe = Read-Equipe $moi
		$tache = Get-Tache $equipe $id
		if (-not $tache) { Stop-Avec "$id n'existe pas dans $FichierTaches." 1 }
		$avertissement = Get-Avertissement $equipe $moi $id
		if ($tache.Faite) { Stop-Avec "ATTENTION : $avertissement`nRien n'a été réservé." 2 }
		if ($equipe.Reservations | Where-Object { $_.Id -eq $id -and $_.Qui -eq $moi }) { Stop-Avec "$id est déjà réservée par toi : la reprendre ($chemin)." 0 }

		$alertes = @()
		if ($avertissement) { $alertes += "- $avertissement" }
		$autres = @($equipe.Reservations | Where-Object { $_.Qui -ne $moi -and $_.Id -ne $id })
		foreach ($reservation in $autres) {
			$partages = @(Get-Partages $reservation $depot $objets)
			if ($partages.Count) { $alertes += "- $($reservation.Nom) de $(Get-Personne $reservation.Qui) touche aussi : $($partages -join ', ')" }
		}
		if ($alertes.Count -and -not $Force) {
			Stop-Avec ("ATTENTION, rien n'a été réservé :`n" + ($alertes -join "`n") +
				"`nPrévenir l'équipier et lui demander quoi faire : autre tâche, demande à la personne concernée, ou -Force s'ils se sont mis d'accord.") 2
		}

		$script:infos = @($alertes | ForEach-Object { "Passé outre $_" })
		$manquantes = @(Get-Dependances $equipe $id)
		if ($manquantes.Count) { $script:infos += "Dépendances pas terminées : $($manquantes -join ', '). Se limiter à la partie possible." }
		$proches = @(Get-Ressemblances @{ Reservations = $autres; Taches = @() } $tache.Titre)
		if ($proches.Count) { $script:infos += "Travaux en cours qui ressemblent : $(($proches | ForEach-Object { "$($_.Cle) ($($_.Etat))" }) -join ' ; ')" }
		$miennes = @($equipe.Reservations | Where-Object { $_.Qui -eq $moi -and $_.Etat -eq 'en cours' })
		if ($miennes.Count) { $script:infos += "Tu as déjà en cours : $(($miennes | ForEach-Object { $_.Nom }) -join ', '). Finie ou en pause ? Le dire dans sa réservation." }

		$reprise = ''
		if (Test-Path -LiteralPath "$Racine/$chemin") {
			# Reprise (-Force) : garder les notes de l'auteur précédent.
			$ancien = [IO.File]::ReadAllText("$Racine/$chemin", $Utf8) -replace "`r"
			$reprise = "`nReprise de $(Get-Personne (Get-Champ $ancien 'qui')) le $Aujourdhui. Ses notes :`n`n" +
				($ancien -replace '(?s)^---.*?\n---\n' -replace '(?m)^#', '###').Trim() + "`n"
		}
		$texte = @(
			'---', "qui: $moi", "prenom: $(Get-Prenom $moi)", 'etat: en cours', "debut: $Aujourdhui", "tache: $id", '---', '',
			"# $id", '', '## Tâche', '', "$id $($tache.Titre)", '', '## Ce que la tâche touche', '',
			"- Dépôt : $(if ($depot[0] -eq 'rien') { 'rien' } else { ($depot | ForEach-Object { '`' + $_ + '`' }) -join ', ' })",
			"- Studio : $(if ($objets.Count) { ($objets | ForEach-Object { '`' + $_ + '`' }) -join ', ' } else { 'rien' })",
			'', '## Notes', '', $Notes, $reprise
		) -join "`n"
		[IO.File]::WriteAllText("$Racine/$chemin", $texte.TrimEnd() + "`n", $Utf8)
		@{ Chemins = @($chemin); Message = "[$moi] $id réservée" }
	}
	Write-Sortie ((@("$id est réservée et envoyée : $chemin") + $script:infos) -join "`n")
}

function Invoke-Verifier {
	$moi = Assert-Poste
	$null = Invoke-Git @('fetch', '--quiet', 'origin', 'master') 15
	$equipe = Read-Equipe $moi
	$fichiers = @(Split-Liste $Cible)
	if (-not $fichiers.Count) {
		$fichiers = @((Invoke-Git @('diff', '--name-only', 'origin/master...HEAD')).Texte -split "`n")
		$fichiers += (Invoke-Git @('diff', '--name-only', 'HEAD')).Texte -split "`n"
		$fichiers += (Invoke-Git @('ls-files', '--others', '--exclude-standard')).Texte -split "`n"
		$fichiers = @($fichiers | Where-Object { $_ } | Select-Object -Unique)
	}
	$alertes = foreach ($fichier in $fichiers) {
		foreach ($reservation in Get-Conflits $equipe $moi $fichier.Replace('\', '/')) { "- $fichier : réservé par $(Get-Personne $reservation.Qui) ($($reservation.Nom))" }
	}
	if ($alertes) { Stop-Avec ("ATTENTION, ces fichiers sont réservés par un autre :`n" + ($alertes -join "`n")) 2 }
	Write-Sortie "Aucun conflit avec les réservations des autres ($($fichiers.Count) fichier(s) regardé(s))."
}

function Invoke-Terminer {
	$moi = Assert-Poste
	Sync-Depot
	$equipe = Read-Equipe $moi
	$id = ConvertTo-Id $Cible
	$nom = if ($id) { $id } else { $Cible.Trim() -replace '\.md$' }
	$reservation = $equipe.Reservations | Where-Object { $_.Nom -eq $nom } | Select-Object -First 1
	if ($reservation -and $reservation.Qui -ne $moi) { Stop-Avec "ATTENTION : $nom est la réservation de $(Get-Personne $reservation.Qui), rien n'a été changé." 2 }
	if (-not $reservation -and -not $id) { Stop-Avec "Aucune réservation « $nom » dans $DossierEnCours." 1 }
	$suite = " ($Aujourdhui, $moi" + $(if ($Note) { " ; $Note" }) + ')'
	if ($id) {
		$script:trouve = $false
		Edit-Taches {
			param($lignes)
			$i = Find-Ligne $lignes $id
			if ($i -lt 0) { return }
			$script:trouve = $true
			$lignes[$i] = ($lignes[$i] -replace ' \(assignée : [^)]*\)' -replace '^- \[ \]', '- [x]') + $suite
		}
		if (-not $script:trouve) { Stop-Avec "$id n'est pas dans les tâches à faire de $FichierTaches." 1 }
	}
	else { $id = Add-HorsPlan ($nom -replace ' - P\d$') $suite 'x' }
	if ($reservation) { Remove-Item -LiteralPath "$Racine/$($reservation.Chemin)" }
	Write-Sortie "$id cochée$(if ($reservation) { ', réservation retirée' }). Reste à valider et envoyer (git commit, pull, push)."
}

# ---------------------------------------------------------------- hooks

function Read-Entree {
	$lecteur = New-Object IO.StreamReader ([Console]::OpenStandardInput()), $Utf8
	$texte = $lecteur.ReadToEnd()
	if ($texte.Trim()) { return $texte | ConvertFrom-Json }
	return $null
}

function Write-Reponse([hashtable]$Reponse) {
	Write-Sortie ($Reponse | ConvertTo-Json -Depth 5 -Compress)
}

function Write-Contexte([string]$Texte) {
	Write-Reponse @{ hookSpecificOutput = @{ hookEventName = 'PreToolUse'; additionalContext = $Texte } }
}

function Get-Empreinte($Equipe, [string]$Moi) {
	$Equipe.Reservations | Where-Object { $_.Qui -ne $Moi } | ForEach-Object { "$(Format-Reservation $_ $Moi) · $($_.Titre)" }
}

function Get-FichierSession($Entree) {
	return "$(Get-DossierEtat)/session-$("$($Entree.session_id)" -replace '[^\w-]').txt"
}

# Ce que cette session sait déjà : l'heure, puis les réservations des autres.
function Write-Vu($Entree, $Equipe, [string]$Moi) {
	Write-Lignes (Get-FichierSession $Entree) (@("$(Get-Secondes)") + @(Get-Empreinte $Equipe $Moi))
}

# Index pour hook.sh : le dernier morceau de chaque nom réservé. Absent d'un chemin, ce chemin est libre à coup sûr.
function Write-Index($Equipe, [string]$Moi) {
	$depot = @()
	$miens = @()
	foreach ($reservation in $Equipe.Reservations) {
		$morceaux = @($reservation.Elements | Where-Object { $_.Genre -eq 'depot' } |
				ForEach-Object { ($_.Nom.Split('*')[0] -split '[/\\]' | Where-Object { $_ } | Select-Object -Last 1) })
		if ($reservation.Qui -eq $Moi) { $miens += $morceaux } else { $depot += $morceaux + $reservation.Nom }
	}
	$dossier = Get-DossierEtat
	Write-Lignes "$dossier/depot" @($depot | Select-Object -Unique)
	Write-Lignes "$dossier/miens" @($miens | Select-Object -Unique)
	Write-Lignes "$dossier/studio" @(Get-ObjetsReserves $Equipe $Moi | ForEach-Object { $_.Court })
}

function Get-ObjetsReserves($Equipe, [string]$Moi) {
	foreach ($reservation in $Equipe.Reservations | Where-Object { $_.Qui -ne $Moi }) {
		foreach ($element in $reservation.Elements | Where-Object { $_.Genre -eq 'studio' -and $_.Nom.Contains('.') }) {
			$dernier = ($element.Nom -split '\.')[-1]
			if ($dernier.Length -ge 5) { @{ Court = $dernier; Texte = "$($element.Nom) ($(Get-Personne $reservation.Qui), $($reservation.Nom))" } }
		}
	}
}

function Invoke-HookSession {
	$entree = Read-Entree
	$pull = Invoke-Git @('pull', '--rebase', '--autostash') 45
	$dossier = Get-DossierEtat
	Get-ChildItem -LiteralPath $dossier -Filter 'session-*.txt' | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item
	Set-Frais
	$moi = Get-Poste
	$equipe = Read-Equipe $moi
	Write-Vu $entree $equipe $moi
	Write-Index $equipe $moi
	$texte = Format-Etat $equipe $moi
	if (-not $pull.Ok) { $texte = "ATTENTION : git pull a échoué, le régler avant tout.`n$($pull.Erreur)`n`n$texte" }
	if (-not $moi) { $texte = "CLAUDE.local.md manque : dérouler « Équipe/Première session.md ».`n`n$texte" }
	Write-Sortie ($texte + "`n`nAvant de commencer quoi que ce soit : si la demande de l'équipier ressemble, même avec d'autres mots, à un travail en cours chez un autre, assigné à un autre ou déjà fait, le lui dire et attendre sa réponse.")
}

function Invoke-HookMessage {
	$entree = Read-Entree
	Update-Distant
	$moi = Get-Poste
	$equipe = Read-Equipe $moi
	$pourClaude = @()
	$pourHumain = @()

	$ids = @([regex]::Matches("$($entree.prompt)", '(?i)\b([TH])-?(\d{3})\b') |
			ForEach-Object { "$($_.Groups[1].Value.ToUpper())-$($_.Groups[2].Value)" } | Select-Object -Unique -First 5)
	foreach ($id in $ids) {
		$avertissement = Get-Avertissement $equipe $moi $id
		if ($avertissement) { $pourHumain += "⚠ $avertissement" }
	}
	if ($pourHumain.Count) {
		$pourClaude += ($pourHumain -join "`n") + "`nSi l'équipier veut commencer cette tâche : le prévenir et attendre sa réponse avant toute modification."
	}

	$fichier = Get-FichierSession $entree
	$avant = if (Test-Path -LiteralPath $fichier) { @([IO.File]::ReadAllLines($fichier, $Utf8) | Select-Object -Skip 1) } else { @() }
	$apres = @(Get-Empreinte $equipe $moi)
	$nouvelles = @($apres | Where-Object { $avant -notcontains $_ })
	$parties = @($avant | Where-Object { $apres -notcontains $_ })
	Write-Vu $entree $equipe $moi
	Write-Index $equipe $moi
	if ($nouvelles.Count -or $parties.Count) {
		$noms = @($apres | ForEach-Object { ($_ -split ' · ')[0] })
		$bouge = @($nouvelles | ForEach-Object { "Équipe, en cours : $_" })
		$bouge += @($parties | Where-Object { $noms -notcontains ($_ -split ' · ')[0] } | ForEach-Object { "Équipe, libéré : $_" })
		$pourHumain += $bouge
		$pourClaude += "Les réservations des autres ont changé :`n" + ($bouge -join "`n")
	}
	if (-not $pourClaude.Count) { return }
	Write-Reponse @{
		systemMessage      = $pourHumain -join "`n"
		hookSpecificOutput = @{ hookEventName = 'UserPromptSubmit'; additionalContext = $pourClaude -join "`n`n" }
	}
}

function Invoke-HookOutil {
	$entree = Read-Entree
	$moi = Get-Poste
	if (-not $moi) { return }
	Update-Distant
	$equipe = Read-Equipe $moi
	Write-Index $equipe $moi

	if ($entree.tool_name -like 'mcp__*') {
		$code = $entree.tool_input | ConvertTo-Json -Depth 8 -Compress
		$objets = @(Get-ObjetsReserves $equipe $moi)
		$reserves = @($objets | Where-Object { $code -match "\b$([regex]::Escape($_.Court))\b" } | ForEach-Object { $_.Texte })
		if ($reserves) { Write-Contexte "Objets de Studio réservés par un autre : $($reserves -join ' ; '). Les lire est permis ; avant de les modifier, prévenir l'équipier et attendre sa réponse." }
		return
	}

	$chemin = "$($entree.tool_input.file_path)$($entree.tool_input.notebook_path)"
	if (-not $chemin) { return }
	$complet = [IO.Path]::GetFullPath($chemin)
	$base = [IO.Path]::GetFullPath($Racine) + '\'
	if (-not $complet.StartsWith($base, [StringComparison]::OrdinalIgnoreCase)) { return }
	$fichier = $complet.Substring($base.Length).Replace('\', '/')

	$conflits = @(Get-Conflits $equipe $moi $fichier)
	$conflits += @($equipe.Reservations | Where-Object { $_.Chemin -eq $fichier -and $_.Qui -ne $moi })
	if ($conflits.Count) {
		$detail = ($conflits | ForEach-Object { "$($_.Qui) $($_.Prenom), $($_.Nom) : $($_.Titre)" }) -join "`n"
		Write-Reponse @{
			hookSpecificOutput = @{
				hookEventName            = 'PreToolUse'
				permissionDecision       = 'ask'
				permissionDecisionReason = "⚠ $fichier est réservé par un autre ($detail). Le modifier maintenant peut créer un conflit. À n'accepter que si vous vous êtes mis d'accord ; l'ajouter alors à ta réservation pour ne plus voir ce rappel."
			}
		}
		return
	}

	if ($fichier -notmatch '^(src|assets)/' -or (Test-Commun $fichier)) { return }
	$miennes = @($equipe.Reservations | Where-Object { $_.Qui -eq $moi })
	if (-not $miennes.Count) {
		Write-Contexte "$moi n'a aucune réservation en cours : réserver la tâche (skill prendre-tache) avant de modifier $fichier."
	}
	elseif (-not ($miennes | Where-Object { Test-Reserve $_ $fichier })) {
		Write-Contexte "$fichier n'est annoncé dans aucune réservation de ${moi} : l'ajouter à « Ce que la tâche touche » et envoyer la réservation, pour que les autres le sachent."
	}
}

switch ($Commande) {
	'etat' {
		$null = Invoke-Git @('fetch', '--quiet', 'origin', 'master') 15
		$moi = Get-Poste
		Write-Sortie (Format-Etat (Read-Equipe $moi) $moi)
	}
	'chercher' {
		$null = Invoke-Git @('fetch', '--quiet', 'origin', 'master') 15
		$proches = @(Get-Ressemblances (Read-Equipe (Get-Poste)) $Cible)
		Write-Sortie $(if ($proches.Count) { ($proches | ForEach-Object { "- $($_.Titre) ($($_.Etat))" }) -join "`n" } else { 'Rien de ressemblant.' })
	}
	'ajouter' { Invoke-Ajouter }
	'assigner' { Invoke-Assigner }
	'prendre' { Invoke-Prendre }
	'verifier' { Invoke-Verifier }
	'terminer' { Invoke-Terminer }
	{ $_ -like 'hook-*' } {
		# Un hook ne doit jamais bloquer le travail : en cas d'erreur, il l'écrit dans stderr et laisse passer.
		try {
			switch ($Commande) {
				'hook-session' { Invoke-HookSession }
				'hook-message' { Invoke-HookMessage }
				'hook-outil' { Invoke-HookOutil }
			}
		}
		catch { [Console]::Error.WriteLine("equipe.ps1 $Commande : $_ $($_.InvocationInfo.PositionMessage)") }
		exit 0
	}
	default { Stop-Avec "Commande inconnue : $Commande (voir l'en-tête de outils/equipe/equipe.ps1)." 1 }
}
