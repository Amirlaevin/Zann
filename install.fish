#!/usr/bin/env fish
# install.fish — relie les fichiers du dépôt à leur emplacement (liens symboliques)
# puis vérifie les dépendances. N'installe aucun paquet, ne supprime aucun fichier
# modifié : un fichier existant différent est mis de côté en .bak-DATE.
#
# Usage : ./install.fish   (relançable sans risque)

set -l repo (path resolve (status dirname))

# Paires source (dans le dépôt) → destination
set -l links \
    config/zann.conf ~/.config/yt-dlp/zann.conf \
    fish/ytdl.fish ~/.config/fish/functions/ytdl.fish \
    bin/ytdl-albums ~/.local/bin/ytdl-albums

set -l errors 0

echo "== Liens symboliques"
for i in (seq 1 2 (count $links))
    set -l src $repo/$links[$i]
    set -l dst $links[(math $i + 1)]

    if not test -e $src
        echo "  !! source absente : $src"
        set errors (math $errors + 1)
        continue
    end

    # Déjà en place : rien à faire
    if test -L $dst; and test (readlink $dst) = $src
        echo "  ok  $dst"
        continue
    end

    mkdir -p (path dirname $dst)

    if test -L $dst
        # Ancien lien (autre cible ou cassé) : remplacé
        echo "  ~~  ancien lien remplacé ($dst → "(readlink $dst)")"
        rm $dst
    else if test -e $dst
        if cmp -s $src $dst
            # Copie identique : aucune perte
            rm $dst
        else
            set -l bak $dst.bak-(date +%Y%m%d-%H%M%S)
            mv $dst $bak
            echo "  ~~  fichier différent mis de côté : $bak"
        end
    end

    ln -s $src $dst
    echo "  ->  $dst"
end

# Dossier de l'archive (yt-dlp ne crée pas le dossier parent)
mkdir -p ~/.local/share/zann

# Le script Python doit être exécutable pour être lancé via le lien
if not test -x $repo/bin/ytdl-albums
    chmod +x $repo/bin/ytdl-albums
    echo "  ~~  droit d'exécution ajouté à bin/ytdl-albums"
end

echo "== Dépendances"
set -l missing
for cmd in yt-dlp ffmpeg deno python3
    command -q $cmd; or set -a missing $cmd
end
if command -q python3
    # Modules Python : mutagen (tags M4A), ytmusicapi (repli Topic),
    # yt_dlp_ejs (défis JavaScript YouTube, avec deno)
    for mod in mutagen ytmusicapi yt_dlp_ejs
        python3 -c "import $mod" 2>/dev/null; or set -a missing "$mod (module Python)"
    end
end

if test (count $missing) -eq 0
    echo "  ok  tout est présent"
else
    for m in $missing
        echo "  !!  manquant : $m"
    end
    set errors (math $errors + (count $missing))
end

if not contains -- ~/.local/bin $PATH
    echo "  !!  ~/.local/bin n'est pas dans le PATH (fish_add_path ~/.local/bin)"
    set errors (math $errors + 1)
end

test $errors -eq 0
