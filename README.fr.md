[🇬🇧 English](README.md)

# zann

Télécharge la musique de YouTube / YouTube Music pour un baladeur : meilleur audio disponible en M4A sans réencodage, tags complets, cover carrée intégrée, rangement **Artiste / Album / Piste**.

Surcouche à [yt-dlp](https://github.com/yt-dlp/yt-dlp) : un profil de config, une fonction fish et un petit script pour les artistes sans chaîne officielle.

## Utilisation

```fish
ytdl <lien>                 # morceau, album, playlist ou chaîne d'artiste
ytdl liste.txt              # un lien par ligne (# = commentaire)
ytdl lien1 liste.txt lien2  # mélange possible
ytdl -v <lien>              # options yt-dlp acceptées (forme --option=valeur)
```

- **Chaîne d'artiste** (`@pseudo` ou `/channel/UC…`) : récupère tous ses albums, EP et singles.
- **Artiste sans chaîne officielle** (chaîne « Topic ») : la liste des sorties est récupérée automatiquement via YouTube Music (`ytdl-albums`), rien à faire de plus.
- **Déjà téléchargé** : ignoré grâce à l'archive, on peut relancer sans risque.

```fish
ytdl-albums <ID UC…>        # liste seule des albums d'un artiste (debug)
```

## Installation

Dépendances : `yt-dlp`, `ffmpeg`, `python-mutagen`, `deno`, `yt-dlp-ejs`, `python-ytmusicapi`.

```fish
git clone https://github.com/Amirlaevin/Zann.git ~/Zann
fish ~/Zann/install.fish
```

Le script met les fichiers en place (liens vers le dépôt : une mise à jour du dépôt suffit) et signale les dépendances manquantes, sans rien installer.

Les morceaux arrivent dans `~/Music/Zann`, rangés par artiste.

## Limites connues

- La commande `ytdl` ne fonctionne que dans fish.
- Vidéos avec vérification d'âge : ignorées (pas de cookies).
- Clips glissés par YouTube dans certains albums : téléchargés tels quels (titre moins propre).

## Licence

GPL-3.0
