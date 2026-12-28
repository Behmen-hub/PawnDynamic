-- PawnDynamic (MIT License)
-- French localization (frFR).

local _, ns = ...

local locale = ns:NewLocale("frFR")
if not locale then
    return
end

local L = locale.strings

L["Attributes"] = "Attributs"
L["Offense"] = "Attaque"
L["Weapon damage"] = "Dégâts d'arme"
L["Spells"] = "Sorts"
L["Resistances"] = "Résistances"
L["Armor types"] = "Types d'armure"
L["Weapon types"] = "Types d'arme"

L["Strength"] = "Force"
L["Agility"] = "Agilité"
L["Stamina"] = "Endurance"
L["Intellect"] = "Intelligence"
L["Spirit"] = "Esprit"
L["Attack power"] = "Puissance d'attaque"
L["Ranged attack power"] = "Puiss. d'attaque à distance"
L["Feral attack power"] = "Puiss. d'attaque farouche"
L["Hit %"] = "Toucher %"
L["Crit %"] = "Critique %"
L["Expertise %"] = "Expertise %"
L["Weapon skill"] = "Compétence d'arme"
L["Haste %"] = "Hâte %"
L["Armor penetration"] = "Pénétration d'armure"
L["Main-hand DPS"] = "DPS main droite"
L["Main-hand min damage"] = "Dégâts min main droite"
L["Main-hand max damage"] = "Dégâts max main droite"
L["Main-hand hit damage"] = "Dégâts mêlée / coup (moy.)"
L["Main-hand speed"] = "Vitesse main droite"
L["Off-hand DPS"] = "DPS main gauche"
L["Off-hand speed"] = "Vitesse main gauche"
L["Ranged / wand DPS"] = "DPS distance / baguette"
L["Ranged min damage"] = "Dégâts min distance"
L["Ranged max damage"] = "Dégâts max distance"
L["Ranged hit damage"] = "Dégâts distance / tir (moy.)"
L["Ranged speed"] = "Vitesse à distance"
L["Speed baseline"] = "Base de vitesse"
L["Spell damage"] = "Dégâts des sorts"
L["Healing"] = "Soins"
L["Arcane damage"] = "Dégâts des Arcanes"
L["Fire damage"] = "Dégâts de Feu"
L["Frost damage"] = "Dégâts de Givre"
L["Nature damage"] = "Dégâts de Nature"
L["Shadow damage"] = "Dégâts d'Ombre"
L["Holy damage"] = "Dégâts du Sacré"
L["Mana per 5 sec"] = "Mana toutes les 5 s"
L["Spell penetration"] = "Pénétration des sorts"
L["Armor"] = "Armure"
L["Defense"] = "Défense"
L["Dodge %"] = "Esquive %"
L["Parry %"] = "Parade %"
L["Block %"] = "Blocage %"
L["Block value"] = "Valeur de blocage"
L["Health per 5 sec"] = "Vie toutes les 5 s"
L["Resilience"] = "Résilience"
L["All resistances"] = "Toutes les résistances"
L["Arcane resistance"] = "Résistance aux Arcanes"
L["Fire resistance"] = "Résistance au Feu"
L["Frost resistance"] = "Résistance au Givre"
L["Nature resistance"] = "Résistance à la Nature"
L["Shadow resistance"] = "Résistance à l'Ombre"
L["Include Raid Resistance Buff (+60)"] = "Inclure le buff de résistance de raid (+60)"
L["Scale % stats by level (< 60)"] = "Adapter les % au niveau (< 60)"
L["Scale % stats by level tooltip"] = "Ajuste proportionnellement les statistiques en pourcentage (Critique %, Toucher %, Hâte %, Expertise %, Compétence d'arme, Défense, Esquive %, Parade %, Blocage %) sous le niveau 60 (facteur Niveau / 60, soit 100 % au niveau 60). Désactivez pour utiliser les poids bruts dès la phase de montée de niveau."
L["Raid resistance buff tooltip"] = "Ajoute +60 de résistance via auras de paladin, totems de chaman, Aspect de la nature ou Protection contre l'ombre pour planifier un équipement non buffé. Passe automatiquement à 0 lorsque le buff de raid correspondant est actif sur vous (aucun double comptage). Flacons, jujus et potions actifs sont détectés automatiquement."

L["Cloth"] = "Tissu"
L["Leather"] = "Cuir"
L["Mail"] = "Mailles"
L["Plate"] = "Plaques"
L["Shield"] = "Bouclier"
L["1H Axe"] = "Hache 1M"
L["2H Axe"] = "Hache 2M"
L["Bow"] = "Arc"
L["Crossbow"] = "Arbalète"
L["Dagger"] = "Dague"
L["Fist weapon"] = "Arme de pugilat"
L["Gun"] = "Fusil"
L["1H Mace"] = "Masse 1M"
L["2H Mace"] = "Masse 2M"
L["Polearm"] = "Arme d'hast"
L["Relic"] = "Relique"
L["Staff"] = "Bâton"
L["1H Sword"] = "Épée 1M"
L["2H Sword"] = "Épée 2M"
L["Thrown weapon"] = "Arme de jet"
L["Wand"] = "Baguette"
L["Off-hand weapon"] = "Arme main gauche"
L["Off-hand frill"] = "Objet main gauche"

L["Scale"] = "Profil"
L["Weights"] = "Pondérations"
L["Caps & Dynamics"] = "Caps & Dynamique"
L["Compare"] = "Comparer"
L["Enchants"] = "Enchantements"
L["Options"] = "Options"
L["Getting started / About"] = "Premiers pas / À propos"

L["My scales"] = "Mes profils"
L["Other scales"] = "Autres profils"
L["Starter templates"] = "Modèles de départ"
L["Automatic"] = "Automatique"
L["Manual"] = "Manuel"
L["Auto follows your active talent tree."] = "Automatique suit le modèle de votre arbre de talents actif."
L["Manual lets you enable and customize multiple profiles."] = "Manuel vous permet d'activer et de personnaliser plusieurs profils."
L["Show this scale in tooltips"] = "Afficher dans l'infobulle"
L["Rename"] = "Renommer"
L["Delete"] = "Supprimer"
L["Change color"] = "Couleur"
L["Reset defaults"] = "Réinitialiser"
L["Import"] = "Importer"
L["Export"] = "Exporter"
L["Export all"] = "Tout exporter"
L["New"] = "Nouveau"
L["From template"] = "Modèle"
L["Copy"] = "Copier"
L["Read-only template"] = "Modèle de départ (créez une copie pour tout personnaliser)"
L["Custom scale"] = "Profil personnalisé"
L["No scale selected"] = "Aucun profil sélectionné"
L["Enter profile name:"] = "Nom du profil :"
L["Enter new name for %s:"] = "Nouveau nom pour %s :"
L["Enter name for copy of %s:"] = "Nom de la copie de %s :"
L["Type \"%s\" to confirm deletion:"] = "Tapez \"%s\" pour confirmer :"
L["Type \"%s\" to confirm overwrite:"] = "Tapez \"%s\" pour confirmer l'écrasement :"
L["DELETE_CONFIRM_WORD"] = "SUPPRIMER"
L["Type \"%s\" to permanently delete profile \"%s\":"] = "Tapez \"%s\" pour supprimer définitivement le profil \"%s\" :"
L["Paste Pawn v1 string:"] = "Coller la chaîne Pawn v1 :"
L["Copy Pawn v1 string (Ctrl+C):"] = "Copier la chaîne Pawn v1 (Ctrl+C) :"
L["Choose class & template:"] = "Choisir classe & modèle :"
L["Overwrite existing scale?"] = "Écraser le profil existant ?"
L["OK"] = "OK"
L["Cancel"] = "Annuler"
L["Create"] = "Créer"
L["Close"] = "Fermer"

L["Stat weights for %s"] = "Pondérations pour %s"
L["Yellow values are customized."] = "Les valeurs en jaune ont été modifiées."
L["Normalize values (like Wowhead)"] = "Normaliser les valeurs"
L["Hide 1H upgrades"] = "Masquer les améliorations 1M"
L["Hide 2H upgrades"] = "Masquer les améliorations 2M"
L["Disable Dual-Wield"] = "Désactiver l'ambidextrie"
L["Unusable armor & weapon types"] = "Types d'armures et d'armes inutilisables"
L["Unusable"] = "Inutilisable"
L["Select a stat or edit values directly. Press Tab for next row."] = "Modifiez directement les valeurs. Tab passe au champ suivant."
L["Clear value"] = "Effacer"

L["Live Character Stats & Cap Status"] = "Statistiques en direct & état des caps"
L["Profile Cap Configuration"] = "Configuration des caps du profil"
L["Cap engine active"] = "Moteur de caps actif"
L["Talent integration active"] = "Intégration des talents active"
L["Tank mode"] = "Mode Tank"
L["Target enemy level"] = "Niveau de la cible"
L["Even level (+0)"] = "Même niveau (+0)"
L["Dungeon boss (+2)"] = "Boss de donjon (+2)"
L["Raid boss (+3)"] = "Boss de raid (+3)"
L["Hit mode"] = "Mode de toucher"
L["Melee"] = "Mêlée"
L["Spell"] = "Sorts"
L["Avoidance detail format"] = "Raté %.1f%% · Esq %.1f%% · Par %.1f%% · Bloq %.1f%%"
L["Avoidance detail offset format"] = "Raté %.1f%% · Esq %.1f%% · Par %.1f%% · Bloq %.1f%% (+%.0f%%)"
L["Stat Prio Generator"] = "Générateur de priorité"
L["Profile name:"] = "Nom du profil :"
L["Role:"] = "Rôle :"
L["Tank"] = "Tank"
L["Melee DPS"] = "DPS Mêlée"
L["Ranged DPS"] = "DPS Distance"
L["Caster DPS"] = "DPS Sorts"
L["Healer"] = "Soigneur"
L["Load default prio"] = "Charger défaut"
L["Available stats"] = "Stats disponibles"
L["Show all class stats"] = "Afficher toutes les stats de classe"
L["Your priority (1 = highest)"] = "Votre priorité (1 = max)"
L["Drag to reorder"] = "Glisser pour réordonner"
L["Click + on the left to add stats."] = "Cliquez sur + à gauche pour ajouter des stats."
L["Calculated weights preview"] = "Aperçu des poids calculés"
L["Create as new profile"] = "Créer nouveau profil"
L["Apply to current profile"] = "Appliquer au profil actuel"
L["[Synergy]"] = "[Synergie]"
L["[Base]"] = "[Base]"
L["Prio list is empty."] = "Veuillez ajouter au moins une statistique."
L["Target: %s (Level %d)"] = "Cible : %s (Niveau %d)"
L["Hit cap (%)"] = "Cap Toucher (%)"
L["Spell hit cap (%)"] = "Cap Toucher sorts (%)"
L["Defense (Crit immune)"] = "Défense (Immunité critique)"
L["Expertise cap (%)"] = "Cap Expertise (%)"
L["Armor cap (75% DR)"] = "Cap Armure (75% Réd.)"
L["Avoidance (Uncrushable)"] = "Évitement (Immunité écrasement)"
L["Haste cap (GCD)"] = "Cap Hâte (GCD)"
L["Dual-wield auto-detected"] = "Ambidextrie détectée automatiquement"
L["Optional Spirit Target (0 = no limit)"] = "Objectif d'Esprit optionnel (0 = sans limite)"
L["Spirit target tooltip"] = "L'Esprit n'a pas de cap fixe en jeu. Saisissez si besoin un objectif personnel de régénération de mana (ex. 300 pour les soigneurs). L'Esprit au-delà de ce seuil est dévalué sur les objets. Laissez à 0 pour conserver toute sa valeur."
L["Optional Spell Damage Target (0 = no limit)"] = "Objectif de Dégâts des sorts optionnel (0 = sans limite)"
L["Spell damage target tooltip"] = "Les dégâts des sorts n'ont pas de cap fixe en jeu. Saisissez si besoin un objectif personnel. Les points au-delà de ce seuil sont dévalués via le calcul delta. Laissez à 0 pour aucune limite."
L["Optional Healing Target (0 = no limit)"] = "Objectif de Soins optionnel (0 = sans limite)"
L["Healing target tooltip"] = "Les soins n'ont pas de cap fixe en jeu. Saisissez si besoin un objectif personnel de bonus aux soins. Les points au-delà de ce seuil sont dévalués via le calcul delta. Laissez à 0 pour aucune limite."
L["Note: Shift into Bear Form when comparing items for an accurate 75% armor cap calculation."] = "Remarque : Passez en forme d'ours pour comparer les objets afin d'obtenir un calcul exact du cap d'armure à 75 %."
L["Active talents:"] = "Talents actifs :"
L["Under cap"] = "Sous le cap"
L["Cap reached (reduced)"] = "Cap atteint (réduit)"
L["Cap reached (weight = 0)"] = "Cap atteint (poids = 0)"
L["Not active"] = "Inactif"
L["Automatic cap mechanics note"] = "Tous les caps mécaniques (Toucher, Toucher sorts, Défense, Expertise, Armure, Évitement, Ambidextrie et Hâte) sont calculés automatiquement selon votre niveau, la cible choisie, vos armes et vos talents/buffs actifs."

L["Compare items for %s"] = "Comparer des objets (%s)"
L["Left item"] = "Objet de gauche"
L["Right item"] = "Objet de droite"
L["Load equipped"] = "Charger équipé"
L["‹ Swap ›"] = "‹ Échanger ›"
L["Clear"] = "Vider"
L["Drop an item or paste an item link / ID below, or pick from equipped / bags:"] = "Déposez un objet, collez un lien/ID ou sélectionnez dans votre équipement/sacs :"
L["Pick from equipped"] = "Équipement"
L["Pick from bags"] = "Sacs"
L["Stat"] = "Statistique"
L["Raw EP"] = "EP brut"
L["Effective (Cap Delta)"] = "Effectif (Delta Cap)"
L["Difference"] = "Différence"
L["Total Base Score"] = "Score total de base"
L["Cap-Adjusted Score"] = "Score ajusté au cap"
L["Net Cap Loss"] = "Perte de cap"
L["Verdict"] = "Verdict"
L["Empty slot"] = "Emplacement vide"
L["Upgrade: %s"] = "Amélioration : %s"
L["Downgrade: %s"] = "Régression : %s"
L["Equal"] = "Équivalent"

L["Tooltip display"] = "Affichage infobulle"
L["Only show upgrades"] = "Afficher uniquement les améliorations"
L["Show values and upgrades"] = "Afficher scores et améliorations"
L["Show only values"] = "Afficher uniquement les scores"
L["Show current (enchanted) & base values"] = "Afficher valeurs actuelles et de base"
L["Align tooltip values right"] = "Aligner les valeurs à droite"
L["Add blank line before values"] = "Ajouter une ligne vide avant les valeurs"
L["Color tooltip border on upgrades"] = "Colorer la bordure de l'infobulle"
L["Healing-to-SpellDamage fallback (1/3)"] = "Soins vers dégâts des sorts (1/3)"
L["Advisors & Bags"] = "Conseillers & Sacs"
L["Bag upgrade arrows"] = "Flèches d'amélioration dans les sacs"
L["Quest reward arrows & gold coin"] = "Flèches de quête & pièce d'or"
L["Loot roll advisor"] = "Conseiller de butin"
L["Announce bag upgrades in chat"] = "Annoncer les améliorations dans le chat"
L["Dagger build (main hand only)"] = "Spé Dagues (main droite uniquement)"
L["Character panel button"] = "Bouton fiche de personnage"
L["Right"] = "Droite"
L["Left"] = "Gauche"
L["Hidden"] = "Masqué"
L["Diagnostics"] = "Diagnostic"
L["Debug mode"] = "Mode débogage"
L["Rescan & wipe caches"] = "Vider le cache et rescanner"

L["%s upgrade"] = "%s amélioration"
L["upgrade - %s"] = "amélioration - %s"
L["%s with %s"] = "%s avec %s"
L["fills an empty slot"] = "remplit un emplacement vide"
L["+%s points"] = "+%s points"
L["replaces zero-score item"] = "remplace un objet sans valeur"
L["Main hand"] = "Main droite"
L["Off hand"] = "Main gauche"
L["replaces: %s"] = "remplace : %s"
L["%s to off hand"] = "%s → Main gauche"
L["replaces %s"] = "remplace %s"
L["%s -> replaces %s"] = "%s → remplace %s"
L["+%dpc Set"] = "+%dp Set"
L["-%dpc Set"] = "-%dp Set"
L["Crafted item:"] = "Objet fabriqué :"
L["Export BiS Profile"] = "Exporter le profil BiS"
L["Import BiS Profile"] = "Importer un profil BiS"
L["Press Ctrl+C to copy this BiS profile string:"] = "Appuyez sur Ctrl+C pour copier cette chaîne de profil BiS :"
L["Paste a PawnDynamicBiS string below:"] = "Collez une chaîne PawnDynamicBiS ci-dessous :"
L["Class mismatch"] = "Classe différente"
L["This BiS profile is for %s, but your character is %s. Import anyway?"] = "Ce profil BiS est pour %s, mais votre personnage est %s. Importer quand même ?"
L["Imported BiS profile \"%s\" (%d items, %d enchants)."] = "Profil BiS « %s » importé (%d objets, %d enchantements)."
L["Skipped %d unknown or invalid ID(s) during BiS import."] = "%d ID inconnu(s) ou invalide(s) ignoré(s) lors de l'import BiS."
L["Sort: A-Z"] = "Tri : A-Z"
L["Sort: Open"] = "Tri : Manquants"
L["Toggle group sorting: Alphabetical (A-Z) vs. Most open items first (completed groups at bottom)."] = "Basculer le tri des groupes : Alphabétique (A-Z) vs. Plus d'objets manquants en premier (groupes terminés en bas)."
L["Alert on open BiS drops & loot rolls"] = "Alerte sur les drops BiS ouverts et jets de butin"
L["Play sound on open BiS drop alert"] = "Jouer un son lors d'une alerte BiS"
L["BiS Drop!"] = "Drop BiS !"
L["Bonus weapon damage"] = "Dégâts d'arme bonus"
L["[Cap]"] = "[Cap]"
L["Base:"] = "Base :"
L["Current:"] = "Actuel :"
L["Total gear score"] = "Score total d'équipement"
L["Click to open PawnDynamic"] = "Cliquer pour ouvrir PawnDynamic"
L["[%s] New upgrade: %s (%s)"] = "[%s] Nouvelle amélioration : %s (%s)"
L["%d upgrade in your bags - /pd scan to list."] = "%d amélioration dans vos sacs - /pd scan."
L["%d upgrades in your bags - /pd scan to list."] = "%d améliorations dans vos sacs - /pd scan."
L["No upgrades found in your bags."] = "Aucune amélioration trouvée dans vos sacs."
L["Items are still loading - try again shortly."] = "Objets en cours de chargement..."
L["Saved %d item - /reload to write to disk."] = "%d objet enregistré - /reload pour sauvegarder."
L["Saved %d items - /reload to write to disk."] = "%d objets enregistrés - /reload pour sauvegarder."
L["PawnDynamic did not finish initializing."] = "PawnDynamic n'a pas fini de s'initialiser."
L["Debug mode enabled."] = "Mode débogage activé."
L["Debug mode disabled."] = "Mode débogage désactivé."
L["Caches cleared and data refreshed."] = "Caches vidés et données actualisées."
L["|cffff4040Error:|r %s (see /pd status)"] = "|cffff4040Erreur :|r %s (voir /pd status)"
L["Commands: /pd (toggle UI) | /pd status | /pd scan | /pd debug [on|off|link] | /pd dump | /pd refresh"] =
    "Commandes : /pd (fenêtre) | /pd status | /pd scan | /pd debug [on|off|lien] | /pd dump | /pd refresh"
L["Shift+Click: Toggle Tooltip"] = "Maj+Clic : Activer l'infobulle"

-- Getting started / About Tab
L["ABOUT_CREDITS"] = "Auteur : Behmen  |  Licence : MIT License (100 % Lua Clean-Room, sans XML)"
L["ABOUT_CAP_TITLE"] = "|cff00d1ff1. Moteur de caps dynamique (Delta) :|r"
L["ABOUT_CAP_INTRO"] = "Avant d'évaluer un objet, PawnDynamic soustrait les statistiques de votre objet équipé et calcule le remplacement par rapport à vos caps :"
L["ABOUT_CAP_FORMULA"] = "Valeur effective = f(StatsPerso - AncienObjet + NouvelObjet) - f(StatsPerso - AncienObjet)"
L["ABOUT_CAP_TARGET"] = "Niveau de la cible (+0 / +2 / +3 ou Auto) : Formules exactes pour Toucher (5 % / 6 % / 8 %), Toucher des sorts (4 % / 6 % / 17 %), Défense immunité critique (Niv*5 + 125/135/140), Expertise (5 % / 5,5 % / 6,5 %, Tanks jusqu'à 14 %) et Armure (75 % réd.)."
L["ABOUT_CAP_AVOIDANCE"] = "Évitement (Immunisé écrasement 100 % / 101,6 % / 102,4 %) : Lorsque Raté + Esquive + Parade + Blocage atteint le cap, seul le blocage tombe à 0 ; Esquive & Parade conservent leur valeur (classes à bouclier)."
L["ABOUT_CAP_REDUCTION"] = "Réduction automatique au-delà : Le combat à deux armes (détecté auto.) met à l'échelle le toucher blanc jusqu'à 24-27 %, et la Hâte reste active à poids réduit au-delà du cap GCD de 50 %."
L["ABOUT_CAP_DRUID"] = "Note Druide : Passez en Forme d'ours lors de la comparaison d'objets pour un calcul exact du cap d'armure à 75 %."
L["ABOUT_TALENTS_TITLE"] = "|cff00d1ff2. Talents & Buffs en direct (C_Traits + UNIT_AURA) :|r"
L["ABOUT_TALENTS_DESC"] = "Détecte les talents indépendamment de la langue via spellID / nodeID, actualise les buffs comme Bouclier sacré via les auras sans double comptage et inclut les talents de toucher par école."
L["ABOUT_PAWN_TITLE"] = "|cff00d1ff3. Compatibilité Pawn v1 :|r"
L["ABOUT_PAWN_DESC"] = "Importation et exportation complètes de chaînes Pawn v1 classiques dans l'onglet « Profil »."
L["ABOUT_COMMANDS_TITLE"] = "|cff00d1ff4. Commandes Slash :|r"
L["ABOUT_CMD_PD"] = "/pd  ou  /pawndynamic — Ouvrir/fermer la fenêtre"
L["ABOUT_CMD_STATUS"] = "/pd status — Stats en direct, caps, talents & journal d'erreurs"
L["ABOUT_CMD_SCAN"] = "/pd scan — Lister toutes les améliorations des sacs dans le chat"
L["ABOUT_CMD_DEBUG"] = "/pd debug [Lien] — Analyse détaillée de l'infobulle & des stats"
L["ABOUT_CMD_DUMP"] = "/pd dump — Enregistrer les valeurs lues dans SavedVariables"
L["ABOUT_CMD_REFRESH"] = "/pd refresh — Vider les caches et tout recalculer"

L["Backup & Sync"] = "Sauvegarde & Sync"
L["Export all profiles"] = "Tout exporter"
L["Import backup"] = "Importer sauvegarde"
L["Copy PawnDynamic backup string (Ctrl+C):"] = "Copier la sauvegarde PawnDynamic (Ctrl+C) :"
L["Paste PawnDynamic backup string:"] = "Coller la sauvegarde PawnDynamic :"
L["No custom profiles to export."] = "Aucun profil personnalisé à exporter."
L["Imported %d profile(s)."] = "%d profil(s) importé(s)."
L["Renamed duplicate(s): %s"] = "Doublon(s) renommé(s) : %s"

L["Evaluation basis (Live / Snapshot)"] = "Base d'évaluation (Direct / Instantané)"
L["Live mode (current gear & spec)"] = "Mode direct (équipement & spé actuels)"
L["Snapshot: %s"] = "Instantané : %s"
L["Bind to Equipment Set"] = "Lier à un ensemble d'équipement"
L["No WoW Equipment Sets found."] = "Aucun ensemble d'équipement WoW trouvé."
L["Update snapshot"] = "Mettre à jour l'instantané"
L["Live mode active"] = "Mode direct actif"
L["Snapshot active (%s · %s · Lv %d)"] = "Instantané actif (%s · %s · Niv. %d)"
L["Snapshot frozen (%s · %s · Lv %d)"] = "Instantané figé (%s · %s · Niv. %d)"
L["Snapshot pending (equip %s & spec)"] = "Instantané en attente (%s & spé)"
L["Snapshot Lv %d (current Lv %d) - briefly activate set & spec to update."] = "Instantané Niv. %d (actuel %d) — activez brièvement l'ensemble et la spé."
L["Equipment set"] = "Ensemble d'équipement"
L["Talent spec"] = "Spécialisation"
L["Live mode active (compares against current gear & spec)"] = "Mode direct actif (compare avec l'équipement et la spé actuels)"
L["Data captured: %s · %s (Lv %d) - active"] = "Données capturées : %s · %s (Niv. %d) – actif"
L["Data captured: %s · %s (Lv %d) - frozen"] = "Données capturées : %s · %s (Niv. %d) – figé"
L["No data captured yet - activate %s & %s once out of combat"] = "Aucune donnée capturée — activez %s & %s hors combat une fois"
L["Snapshot updated for '%s' (%s · %s, Lv %d)."] = "Instantané mis à jour pour '%s' (%s · %s, Niv. %d)."
L["Snapshot updated for '%s' (%s)"] = "Instantané mis à jour pour '%s' (%s)"

L["Enchant Advisor"] = "Conseiller d'enchantements"
L["Enchant Advisor for %s"] = "Conseiller d'enchantements pour %s"
L["Top enchants by current Cap-Delta EP:"] = "Meilleurs enchantements selon le Cap-Delta EP :"
L["All slots"] = "Tous les emplacements"
L["No matching enchants for this profile."] = "Aucun enchantement pertinent pour ce profil."
L["Head"] = "Tête"
L["Shoulder"] = "Épaules"
L["Back"] = "Dos"
L["Chest"] = "Torse"
L["Wrist"] = "Poignets"
L["Hands"] = "Mains"
L["Legs"] = "Jambes"
L["Feet"] = "Pieds"
L["Weapon (1H)"] = "Arme (1M)"
L["Weapon (2H)"] = "Arme (2M)"
L["Ranged"] = "À distance"

-- Clean Enchant Names
L["Lesser Arcanum of Voracity"] = "Arcanum inférieur de voracité"
L["Lesser Arcanum of Protection"] = "Arcanum inférieur de protection"
L["Arcanum of Rapidity"] = "Arcanum de rapidité"
L["Arcanum of Focus"] = "Arcanum de focalisation"
L["Arcanum of Protection"] = "Arcanum de protection"
L["Lesser Arcanum of Constitution"] = "Arcanum inférieur de constitution"
L["Lesser Arcanum of Tenacity"] = "Arcanum inférieur de ténacité"
L["Chromatic Mantle of the Dawn"] = "Mantelet chromatique de l'Aube"

-- About Tab
L["ABOUT_BOX_FEATURES"] = "Fonctionnalités principales"
L["ABOUT_FEAT_CAPS"] = "|cffffffffMoteur Delta Cap dynamique :|r Soustrait l'objet équipé avant d'évaluer le remplacement face aux caps : f(Perso - Ancien + Nouveau) - f(Perso - Ancien)."
L["ABOUT_FEAT_TALENTS"] = "|cffffffffTalents & Buffs en direct (C_Traits + UNIT_AURA) :|r Détecte les talents par spellID/nodeID indépendamment de la langue et suit les auras actives sans double comptage."
L["ABOUT_FEAT_SNAPSHOT"] = "|cffffffffMode Instantané :|r Liez un profil à un ensemble d'équipement & spécialisation. Capture les stats hors combat et les fige lors du changement de spé."
L["ABOUT_FEAT_ENCHANTS"] = "|cffffffffConseiller d'enchantement :|r Onglet dédié « Enchantements » affichant les meilleurs enchantements triés par Cap-Delta pour le profil actif."
L["ABOUT_FEAT_PAWN"] = "|cffffffffPawn v1 & Sauvegarde/Synchro :|r Import/export Pawn v1 complet par profil et chaînes de sauvegarde multi-profils."
L["ABOUT_BOX_CAPS"] = "Niveau cible & Aperçu des caps"
L["ABOUT_TBL_BOSS"] = "+3 (Boss)"
L["ABOUT_TBL_HIT"] = "Toucher (Mêlée / Distance)"
L["ABOUT_TBL_SPELLHIT"] = "Toucher des sorts"
L["ABOUT_TBL_DEFENSE"] = "Défense (Anti-Crit)"
L["ABOUT_TBL_EXPERTISE"] = "Expertise (Esquive / Parade Tank)"
L["ABOUT_TBL_AVOIDANCE"] = "Évitement (Anti-Écrasement)"
L["ABOUT_TBL_ARMOR"] = "Armure (Cap 75 % RD)"
L["ABOUT_BOX_COMMANDS"] = "Commandes Slash"
L["ABOUT_CMD_OPTIONS_HINT"] = "Astuce : Les principaux outils de diagnostic sont aussi disponibles en boutons dans l'onglet « Options »."
L["ABOUT_CMD_SPECDUMP"] = "/pd specdump — Inspecter les ensembles, spé active & liens d'instantané"

-- Options Tab: Diagnostics & Tools
L["Diagnostics & Tools"] = "Diagnostic & Outils"
L["Status"] = "Statut"
L["Bag scan"] = "Scan des sacs"
L["Spec diagnostics"] = "Diag. Spé"
L["Clear caches"] = "Vider caches"
L["Create dump"] = "Créer dump"
L["Reload UI (/reload)"] = "Recharger UI (/reload)"
L["Dump created (%d items) - will be written to disk after /reload."] = "Dump créé (%d objets) – sera enregistré sur disque après /reload."
L["SavedVariables folder: %s"] = "Dossier SavedVariables : %s"

-- Enchant Origins
L["ENCHANT_ORIGIN_ENCHANTING"] = "Enchantement"
L["ENCHANT_ORIGIN_BLACKSMITH"] = "Forge"
L["ENCHANT_ORIGIN_ENGINEERING"] = "Ingénierie"
L["ENCHANT_ORIGIN_THORIUM"] = "Rép. : Confrérie du thorium"
L["ENCHANT_ORIGIN_TIMBERMAW"] = "Rép. : Grumegueules"
L["ENCHANT_ORIGIN_ARGENT_DAWN"] = "Rép. : Aube d'argent"
L["ENCHANT_ORIGIN_LIBRAM_BS"] = "Quête : Steppes Ardentes (Libram)"
L["ENCHANT_ORIGIN_LIBRAM_DM"] = "Quête : Hache-Tripes (Libram)"
L["ENCHANT_ORIGIN_MC"] = "Butin : Cœur du Magma"
L["ENCHANT_ORIGIN_ZG"] = "Butin : Zul'Gurub"
L["ENCHANT_ORIGIN_AQ"] = "Butin : Ahn'Qiraj"
L["ENCHANT_ORIGIN_NAXX"] = "Butin : Naxxramas"
L["ENCHANT_ORIGIN_LEATHERWORKING"] = "Travail du cuir"
L["ENCHANT_ORIGIN_COMMERCE"] = "Rép. : Autorité commerciale / Logistique"
L["ENCHANT_ORIGIN_BARKSKIN"] = "Rép. : Terrier d'Écorce"
L["ENCHANT_ORIGIN_DUNGEON_DROP"] = "Butin de donjon"
L["Mana"] = "Mana"

-- Planificateur BiS & Recettes
L["BiS Planner"] = "Planif. BiS"
L["BiS Profile:"] = "Profil BiS :"
L["Default BiS"] = "BiS par défaut"
L["Recipes"] = "Recettes"
L["Recipes (%d)"] = "Recettes (%d)"
L["Retry"] = "Réessayer"
L["Name required"] = "Nom requis"
L["Name already exists"] = "Ce nom existe déjà"
L["Confirmation does not match"] = "La confirmation ne correspond pas"
L["New BiS Profile"] = "Nouveau profil BiS"
L["Enter name for the new BiS profile:"] = "Nom du nouveau profil BiS :"
L["Duplicate BiS Profile"] = "Dupliquer le profil BiS"
L["Enter name for the copied BiS profile:"] = "Nom de la copie du profil BiS :"
L["Rename BiS Profile"] = "Renommer le profil BiS"
L["Enter new name for the BiS profile:"] = "Nouveau nom pour le profil BiS :"
L["Delete BiS Profile"] = "Supprimer le profil BiS"
L["BIS_DATA_MISSING_TITLE"] = "PawnDynamic_Data non chargé"
L["BIS_DATA_MISSING_DESC"] = "L'addon de base de données LoadOnDemand 'PawnDynamic_Data' n'est pas installé ou est désactivé. Activez-le dans la liste des addons et cliquez sur Réessayer."
L["Neck"] = "Cou"
L["Waist"] = "Taille"
L["Finger 1"] = "Doigt 1"
L["Finger 2"] = "Doigt 2"
L["Trinket 1"] = "Bijou 1"
L["Trinket 2"] = "Bijou 2"
L["Main Hand"] = "Main droite"
L["Off Hand"] = "Main gauche"
L["Ranged / Relic"] = "À distance / Relique"
L["Empty"] = "Vide"
L["Slot: %s"] = "Emplacement : %s"
L["All"] = "Tout"
L["Dungeon"] = "Donjon"
L["Raid"] = "Raid"
L["Quest/World"] = "Quête / Monde"
L["Vendor/PvP"] = "Vendeur / JcJ"
L["Crafting"] = "Artisanat"
L["Search..."] = "Rechercher..."
L["No matching items found."] = "Aucun objet correspondant trouvé."
L["No matching recipes found."] = "Aucune recette correspondante trouvée."
L["Loading %d items..."] = "Chargement de %d objets..."
L["Open caps: %s"] = "Caps ouverts : %s"
L["All active caps reached"] = "Tous les caps actifs sont atteints"
L["Cap suggestion"] = "Suggestion de cap"
L["Equipped"] = "Équipé"
L["In bags"] = "Dans les sacs"
L["Planned in BiS"] = "Prévu en BiS"
L["Left-Click: Select / Assign | Right-Click: Clear"] = "Clic gauche : Sélectionner / Assigner | Clic droit : Vider"
L["Rep"] = "Rép."
L["Quest"] = "Quête"
L["Quest #%d"] = "Quête #%d"
L["Rare"] = "Rare"
L["Vendor"] = "Vendeur"
L["World Drop"] = "Butin mondial"
L["Event"] = "Événement"
L["Recipe"] = "Recette"
L["Blacksmithing"] = "Forge"
L["Leatherworking"] = "Travail du cuir"
L["Tailoring"] = "Couture"
L["Engineering"] = "Ingénierie"
L["Alchemy"] = "Alchimie"
L["Enchanting"] = "Enchantement"
L["Cooking"] = "Cuisine"
L["First Aid"] = "Secourisme"
L["Fishing"] = "Pêche"
L["Mining"] = "Minage"
L["Skinning"] = "Dépeçage"
L["Poisons"] = "Poisons"
L["BiS Checklist"] = "Liste BiS"
L["Open Checklist"] = "Ouvrir la liste"
L["Right-Click: Open BiS Checklist"] = "Clic droit : Liste BiS"
L["%d / %d Items · %d / %d Recipes"] = "%d / %d objets · %d / %d recettes"
L["Open"] = "Manquants"
L["Equipment"] = "Équipement"
L["Group: Source"] = "Grouper : Source"
L["Group: Slot"] = "Grouper : Emplacement"
L["Known"] = "Appris"
L["Drag to resize"] = "Glisser pour redimensionner"
L["No items or recipes in this BiS profile yet."] = "Aucun objet ni recette dans ce profil BiS."
L["All planned items and recipes obtained!"] = "Tous les objets et recettes prévus sont obtenus !"
L["Instances"] = "Instances"
L["Professions"] = "Métiers"
L["Factions"] = "Factions"
L["PvP"] = "JcJ"
L["Bag"] = "Sac"
L["Enchant prefix"] = "Enc:"
L["PLANNED STATS & CAPS (LEVEL %d)"] = "STATS ET CAPS PRÉVUS (NIVEAU %d)"
L["Overall progress: %d / %d Items (%.1f%%)  |  Recipes: %d / %d"] = "Progression : %d / %d objets (%.1f%%)  |  Recettes : %d / %d"
L["DEFENSE & CAPS"] = "DÉFENSE ET CAPS"
L["DEFENSE & CAPS (CRIT & CRUSHING IMMUNE)"] = "DÉFENSE ET CAPS (IMMUN. CRIT & ÉCRAS.)"
L["Crit-Immune: REACHED!"] = "Immun. crit : ATTEINT !"
L["Crushing-Immune: REACHED!"] = "Immun. écras. : ATTEINT !"
L["Avoidance"] = "Évitement"
L["DR"] = "RD"
L["Block"] = "Blocage"
L["Value"] = "Valeur"
L["Dodge"] = "Esquive"
L["Parry"] = "Parade"
L["OFFENSE & HIT CAP"] = "OFFENSIVE ET CAP TOUCHER"
L["Hit Chance"] = "Score de toucher"
L["Spell Hit"] = "Toucher des sorts"
L["Hit Cap: REACHED!"] = "Cap toucher : ATTEINT !"
L["Expertise"] = "Expertise"
L["Melee Crit"] = "Critique mêlée"
L["SPELLS & HEALING"] = "SORTS ET SOINS"
L["Target: REACHED!"] = "Cible : ATTEINTE !"
L["Spell Crit"] = "Critique sorts"
L["Mana Regen (MP5)"] = "Régénération mana (MP5)"
L["ATTRIBUTES & SET BONUSES"] = "CARACTÉRISTIQUES ET BONUS D'ENSEMBLE"
L["No active set bonuses"] = "Aucun bonus d'ensemble actif"
L["ITEM SELECTION & SEARCH (%s)"] = "SÉLECTION ET RECHERCHE (%s)"
L["Search:"] = "Rech. :"
L["PD-Score"] = "PD-Score"
L["Use equipped item"] = "Copier l'objet équipé"
L["No item equipped in this slot"] = "Aucun objet équipé dans cet emplacement"
L["Clear slot"] = "Vider"
L["Paste link"] = "Coller lien"
L["Enter item link or item ID:"] = "Entrer un lien ou un ID d'objet :"
L["Invalid item link or ID"] = "Lien ou ID d'objet invalide"
L["Required recipes for planned BiS items: %d / %d"] = "Recettes requises pour les objets BiS prévus : %d / %d"
L["No recipes required for your currently planned BiS items."] = "Aucune recette requise pour vos objets BiS prévus actuellement."
L["Crafts: %s"] = "Fabrique : %s"
L["World/Quest"] = "Monde/Quête"
L["Left-Click: Select / Assign | Right-Click: Enchant | Shift+Right-Click: Clear"] = "Clic gauche : Choisir / Assigner | Clic droit : Enchanter | Maj+Clic droit : Vider"
L["Left-Click: Select / Assign | Shift+Right-Click: Clear"] = "Clic gauche : Choisir / Assigner | Maj+Clic droit : Vider"
L["SELECT ENCHANT (%s)"] = "CHOISIR UN ENCHANTEMENT (%s)"
L["Remove enchant"] = "Retirer l'enchant."
L["To item selection"] = "Vers les objets"
L["No matching enchants found."] = "Aucun enchantement correspondant trouvé."
L["Left-Click: Assign enchant | Right-Click: Remove"] = "Clic gauche : Assigner | Clic droit : Retirer"
L["BiS Target:"] = "Cible BiS :"
L["BiS Recipe:"] = "Recette BiS :"
L["BiS Drop (%s):"] = "Butin BiS (%s) :"
L["Lv %d"] = "Niv. %d"
L["Lv 60"] = "Niv. 60"
L["HEALTH & MANA"] = "VIE ET MANA"
L["Health"] = "Vie"
L["Unique"] = "Unique"
L["Already planned in partner slot (Unique)"] = "Déjà prévu dans l'emplacement associé (Unique)"
L["Cannot assign item to this slot (Unique / slot restriction)"] = "Impossible d'assigner cet objet à cet emplacement (Unique / restriction d'emplacement)"

locale.scales = {
    WARRIOR = {
        ARMS = { name = "Armes", match = "armes" },
        FURY = { name = "Fureur", match = "fureur" },
        PROTECTION = { name = "Protection", match = "protection" },
    },
    PALADIN = {
        HOLY = { name = "Sacré", match = "sacr" },
        PROTECTION = { name = "Protection", match = "protection" },
        RETRIBUTION = { name = "Vindicte", match = "vindicte" },
    },
    HUNTER = {
        BEAST_MASTERY = { name = "Maîtrise des bêtes", match = "bêtes" },
        MARKSMANSHIP = { name = "Précision", match = "précision" },
        SURVIVAL = { name = "Survie (Mêlée)", match = "survie" },
    },
    ROGUE = {
        ASSASSINATION = { name = "Assassinat", match = "assassinat" },
        COMBAT = { name = "Combat", match = "combat" },
        SUBTLETY = { name = "Finesse", match = "finesse" },
    },
    PRIEST = {
        DISCIPLINE = { name = "Discipline", match = "discipline" },
        HOLY = { name = "Sacré", match = "sacr" },
        SHADOW = { name = "Ombre", match = "ombre" },
        SMITE = { name = "Châtiment" },
    },
    SHAMAN = {
        ELEMENTAL = { name = "Élémentaire", match = "élémentaire" },
        ENHANCEMENT = { name = "Amélioration", match = "amélioration" },
        RESTORATION = { name = "Restauration", match = "restauration" },
    },
    MAGE = {
        ARCANE = { name = "Arcanes", match = "arcane" },
        FIRE = { name = "Feu", match = "feu" },
        FROST = { name = "Givre", match = "givre" },
    },
    WARLOCK = {
        AFFLICTION = { name = "Affliction", match = "affliction" },
        DEMONOLOGY = { name = "Démonologie", match = "démonologie" },
        DESTRUCTION = { name = "Destruction", match = "destruction" },
    },
    DRUID = {
        BALANCE = { name = "Équilibre", match = "équilibre" },
        FERAL_CAT = { name = "Combat farouche (Chat)", match = "farouche" },
        FERAL_BEAR = { name = "Combat farouche (Ours)" },
        RESTORATION = { name = "Restauration", match = "restauration" },
    },
}

locale.talents = {
    ["arcane blast"] = { "déflagration des arcanes" },
    ["mental dexterity"] = { "dextérité mentale" },
    ["mental quickness"] = { "rapidité mentale" },
    ["careful aim"] = { "visée minutieuse" },
    ["champion of the light"] = { "champion de la lumière" },
    ["spiritual guidance"] = { "direction spirituelle" },
    ["living spirit"] = { "esprit vivant" },
    ["holy shield"] = { "bouclier sacré" },
    ["redoubt"] = { "redoute" },
    ["shield block"] = { "maîtrise du blocage" },
    ["shadow focus"] = { "focalisation de l'ombre" },
    ["focused power"] = { "pouvoir focalisé" },
    ["suppression"] = { "suppression" },
    ["arcane focus"] = { "concentration des arcanes" },
    ["elemental precision"] = { "précision élémentaire" },
    ["nature's guidance"] = { "soutien de la nature" },
    ["balance of power"] = { "équilibre de la puissance" },
}

locale.grammar = function(P)
    local NUM, UNREAD, Add = P.NUM, P.UNREAD, P.Add
    local GAP = "[^%d]-"

    local SCHOOLS = {
        arcanes = "ARCANE", arcane = "ARCANE", feu = "FIRE", givre = "FROST",
        nature = "NATURE", ombre = "SHADOW", ombres = "SHADOW", ["sacré"] = "HOLY",
    }

    local WEAPON_SKILLS = {
        ["haches"] = 0, ["haches à deux mains"] = 1, ["arcs"] = 2, ["armes à feu"] = 3,
        ["masses"] = 4, ["masses à deux mains"] = 5, ["armes d'hast"] = 6,
        ["épées"] = 7, ["épées à deux mains"] = 8, ["bâtons"] = 10,
        ["armes de pugilat"] = 13, ["dagues"] = 15, ["armes de jet"] = 16, ["arbalètes"] = 18,
    }

    local rules = {
        { "en combattant", false },
        { " contre ", false },
        { " pendant %d+ s", false },
        { "a une chance", false },
        { "chance de ", false },
        { "vitesse de monture", false },
        { "vitesse sur monture", false },
        { "vitesse de votre monture", false },
        { "vitesse de déplacement", false },
        { "vitesse de course", false },
        { "vitesse de nage", false },

        { "valeur de blocage" .. GAP .. NUM, "BLOCK_VALUE" },
        { "pénétration des sorts" .. GAP .. NUM, "SPELL_PEN" },
        { "résistances magiques de vos cibles" .. GAP .. NUM, "SPELL_PEN", true },
        { "de votre sort ", UNREAD },

        { "coup critique" .. GAP .. NUM .. "%%", "CRIT" },
        { "chances de toucher" .. GAP .. NUM .. "%%", "HIT" },
        { "toucher" .. GAP .. NUM .. "%%", "HIT" },
        { "esquivées ou parées" .. GAP .. NUM .. "%%", "EXPERTISE", true },
        { "expertise" .. GAP .. NUM, "EXPERTISE" },
        { "esquiver" .. GAP .. NUM .. "%%", "DODGE" },
        { "parer" .. GAP .. NUM .. "%%", "PARRY" },
        { "bloquer" .. GAP .. NUM .. "%%", "BLOCK" },
        { "défense augmentée %+" .. NUM, "DEFENSE" },
        { "défense" .. GAP .. NUM, "DEFENSE" },
        { "^([%aéèêàîûô'%- ]+) augmentée?s? %+" .. NUM, P.Skill(WEAPON_SKILLS) },

        { "soins.-de " .. NUM .. " au maximum et les dégâts.-de " .. NUM, P.AddHealingAndDamage },
        { "soins.-jusqu'à " .. NUM .. " et .-dégâts.-jusqu'à " .. NUM, P.AddHealingAndDamage },
        { "dégâts.-de " .. NUM .. " au maximum et les soins.-de " .. NUM, P.AddDamageAndHealing },
        { "dégâts et les soins.-" .. NUM, P.AddSpellPower },
        { "soins et les dégâts.-" .. NUM, P.AddSpellPower },
        { "puissance des sorts" .. GAP .. NUM, P.AddSpellPower },
        { "dégâts infligés par les sorts et effets magiques" .. GAP .. NUM, "SPELL_DAMAGE" },
        { "dégâts infligés par les sorts et effets d?'? ?(%a+)" .. GAP .. NUM, function(stats, school, value)
            if SCHOOLS[school] then
                Add(stats, SCHOOLS[school] .. "_DAMAGE", value)
            else
                return false
            end
        end },
        { "soins prodigués par les sorts" .. GAP .. NUM, P.AddHealing },
        { "soins produits par les sorts" .. GAP .. NUM, P.AddHealing },
        { NUM .. " points? de mana toutes les 5 s", "MP5" },
        { NUM .. " points? de vie toutes les 5 s", "HP5" },
        { "puissance d'attaque" .. GAP .. "félin" .. GAP .. NUM, "FERAL_AP" },
        { "puissance d'attaque à distance" .. GAP .. NUM, "RANGED_AP" },
        { "puissance d'attaque" .. GAP .. NUM, "ATTACK_POWER" },
        { "vitesse d'attaque et d'incantation" .. GAP .. NUM .. "%%", "HASTE" },
        { "vitesse d'attaque à distance" .. GAP .. NUM .. "%%", "HASTE" },
        { "vitesse d'incantation" .. GAP .. NUM .. "%%", "HASTE" },
        { "vitesse d'attaque" .. GAP .. NUM .. "%%", "HASTE" },
        { "score de hâte" .. GAP .. NUM, P.Rating("HASTE") },
        { "hâte" .. GAP .. NUM .. "%%", "HASTE" },
        { "dégâts des armes" .. GAP .. NUM, "BONUS_WEAPON_DMG" },
        { "dégâts en mêlée" .. GAP .. NUM, "BONUS_WEAPON_DMG" },
    }

    local names = {
        ["force"] = "STRENGTH", ["agilité"] = "AGILITY", ["endurance"] = "STAMINA",
        ["intelligence"] = "INTELLECT", ["esprit"] = "SPIRIT", ["toutes les caractéristiques"] = P.AddAllStats,
        ["armure"] = "ARMOR", ["bloquer"] = "BLOCK_VALUE", ["blocage"] = "BLOCK_VALUE",
        ["% bloquer"] = "BLOCK", ["% blocage"] = "BLOCK", ["valeur de blocage"] = "BLOCK_VALUE",
        ["défense"] = "DEFENSE", ["esquive"] = "DODGE", ["% esquive"] = "DODGE",
        ["parade"] = "PARRY", ["% parade"] = "PARRY",
        ["puissance d'attaque"] = "ATTACK_POWER", ["puissance d'attaque à distance"] = "RANGED_AP",
        ["score de toucher"] = P.Rating("HIT"), ["toucher"] = "HIT", ["% toucher"] = "HIT",
        ["score de coup critique"] = P.Rating("CRIT"), ["coup critique"] = "CRIT", ["% coup critique"] = "CRIT",
        ["score de hâte"] = P.Rating("HASTE"), ["hâte"] = "HASTE", ["% hâte"] = "HASTE",
        ["expertise"] = "EXPERTISE", ["puissance des sorts"] = P.AddSpellPower,
        ["dégâts des sorts"] = "SPELL_DAMAGE", ["soins"] = P.AddHealing,
        ["pénétration des sorts"] = "SPELL_PEN", ["toutes les résistances"] = P.AddAllResistances,
        ["résistance aux arcanes"] = "ARCANE_RES", ["résistance au feu"] = "FIRE_RES",
        ["résistance au givre"] = "FROST_RES", ["résistance à la nature"] = "NATURE_RES",
        ["résistance à l'ombre"] = "SHADOW_RES",
        ["dégâts des armes"] = "BONUS_WEAPON_DMG",
        ["dégâts en mêlée"] = "BONUS_WEAPON_DMG",
    }

    local skip = {
        "utiliser :", "chances quand vous touchez :", "ensemble :", "requis",
        "classes :", "races :", "durabilité", "niveau d'objet", "prix de vente", "unique", "lié", "\"",
    }

    local words = {
        equip = "^équipé : (.+)$",
        classes = "^classes : (.+)$",
        set = "^%(%d+%) ensemble",
        setBonus = { "^%((%d+)%)%s*ensemble%s*:%s*(.+)$", "^ensemble%s*%((%d+)%)%s*:%s*(.+)$" },
        range = { "^dégâts : " .. NUM .. " %- " .. NUM, "^" .. NUM .. " %- " .. NUM .. " dégâts" },
        flat = { "^" .. NUM .. " dégâts$" },
        dps = "%(?" .. NUM .. " dégâts par seconde",
        speed = "^vitesse " .. NUM,
        negative = { "^réduit", "^diminue" },
        also = { " et votre ", " et vos ", " et augmente ", " et réduit " },
        plus = " et ",
        name = function(name)
            return name:gsub("^en ", ""):gsub("^de ", "")
        end,
        looseNumbers = true,
    }

    return { rules = rules, names = names, skip = skip, words = words }
end
