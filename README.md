# Voler un Œuf — Planet9 v2 (Édition Combat à l'Épée)

Jeu Roblox complet inspiré de **Voler un Œuf / Steal an Egg** et de la direction artistique **Planet9** (low-poly stylisé féroce, hub radial coloré, 3 shops 3D physiques, horloge holographique géante dans le ciel, zones à raretés mélangées et arène PvP ring de boxe avec pari de pet).

## Fonctionnalités majeures (Planet9 v2)
- **72 Pets Féroces Uniques (`pet_01` → `pet_72`) & 72 Œufs Cuirassés Uniques (`egg_01` → `egg_72`)** : 0 doublon, 0 simple recoloration, échelle croissante par rareté (`1.0x` → `2.6x`), exportés en **160 fichiers `.glb`** via Blender MCP (`72` pets + `72` œufs + `7` épées + `6` auréoles + `3` structures de shops 3D) et synchronisés en temps réel dans `ReplicatedStorage/Assets` + `assets/manifest.json`.
- **8 Zones à Raretés Mélangées & Économie Exponentielle** (`ZonesConfig.luau`) : aucune zone mono-rareté ! Chaque zone mélange 3 à 7 raretés (somme exacte `100 %`) avec PV exponentiels (`1x` → `1600x`) et récompenses de capture exponentielles (`~20` coins en Zone 1 jusqu'à `100 000+` coins en Endgame).
- **Shop de Mutations 3D Physique + Chronomètre Géant Holographique** (`MutationShop3D`) :
  - Rotation synchronisée toutes les **5 minutes (300 s)** visible dans le ciel au-dessus du shop et dans l'UI.
  - **Potions en rotation** : forcer la mutation du prochain œuf sécurisé (`SetPendingMutation`) OU appliquer sur un socle de base.
  - **Stand d'Enchantement Direct (Coins)** : muter directement n'importe quel pet/œuf en base ou en inventaire (`Gold x2`, `Diamond x4`, `Emerald x6`, `Void x10`, `Rainbow x18`, `Glitched x35`, `Ultra Secret x100`).
  - **Drop aléatoire au sol** : somme exacte `100.00 %` (`83.5 + 8 + 4 + 2.2 + 1.2 + 0.8 + 0.25 + 0.05`) + annonce serveur globale sur `Glitched` et `Ultra Secret`.
- **Armurerie & Forge 3D (`SwordArmory3D`)** : enclume, four à lave, râtelier 3D exposant **7 paliers d'épées** (`Bois`, `Fer`, `Acier`, `Cristal`, `Magma`, `Céleste`, `Void`) + 4 améliorations (`Dégâts`, `Vitesse`, `Portée`, `Critique %` à `x2.2` dégâts avec popups `💥 CRIT!`) + traînées lumineuses croissantes.
- **Autel des Auréoles 3D (`HaloAltar3D`)** : 6 paliers d'auréoles équipées au-dessus de la tête avec bonus `WalkSpeed` croissant et aura lumineuse.
- **Arène PvP Ring de Boxe (`PvPArena`)** : portail néon, ring avec cordes rouges, gradins, 2 panneaux 3D `VS` dynamiques et duel 1v1 sécurisé côté serveur (verrouillage anti-scam/anti-duplication + remboursement automatique si déconnexion).
- **Index complet des 72 Pets/Œufs** : silhouettes `???` pour les non découverts, filtres par rareté, récompenses de complétion par rareté et paliers globaux.
- **Palette UI Figma-ready** : `design/ui_palette.tokens.json` synchronisé avec `src/ReplicatedStorage/Config/UITheme.luau`.

## Structure du dépôt
- `assets/manifest.json` — Manifeste complet des 72 pets, 72 œufs, 7 épées, 6 auréoles et 3 shops 3D.
- `design/ui_palette.tokens.json` — Tokens W3C Figma-ready pour l'ensemble des écrans UI.
- `tools/` — Scripts Blender MCP (`generate_3d_assets_v2.py`) et générateur de configs Luau (`sync_luau_configs_v2.py`).
- `src/` — Architecture complète Luau (`ReplicatedStorage/Config`, `ReplicatedStorage/Shared`, `ServerScriptService/Systems`, `StarterPlayer/StarterPlayerScripts`).
