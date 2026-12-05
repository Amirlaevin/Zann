# ytdl — télécharge vers la bibliothèque musicale (Artiste/Album/Piste)
# Installé dans ~/.config/fish/functions/ytdl.fish
#
# Usage : ytdl [options yt-dlp] <lien|fichier.txt> [...]
# Options avec valeur : forme --option=valeur (ex. --cookies=~/yt.txt)
# Chaînes sans onglet Releases (Topic) : sorties récupérées via ytdl-albums
function ytdl --description 'yt-dlp → bibliothèque musicale (Artiste/Album/Piste)'
    set -l conf ~/.config/yt-dlp/zann.conf
    set -l opts
    set -l urls

    if not test -f $conf
        echo "ytdl : profil introuvable ($conf) — lance install.fish depuis le dépôt" >&2
        return 1
    end

    # --- Tri des arguments : options, fichiers .txt, liens
    for arg in $argv
        if string match -q -- '-*' $arg
            # Option yt-dlp (-v, --simulate, --cookies=...)
            set -a opts $arg
        else if test -f "$arg"
            # Fichier .txt : une URL par ligne ; lignes vides et commentaires (#) ignorés
            for line in (string trim < $arg | string match -rv '^(#|$)')
                set -a urls $line
            end
        else
            set -a urls $arg
        end
    end

    if test (count $urls) -eq 0
        echo "Usage : ytdl [options] <lien|fichier.txt> [...]" >&2
        return 1
    end

    # --- Réécriture des liens
    # YouTube Music → YouTube (yt-dlp redirige de toute façon ; évite le warning)
    set urls (string replace -r '^https?://music\.youtube\.com/' 'https://www.youtube.com/' -- $urls)
    # Retire les paramètres de pistage (si, drli, feature, pp), où qu'ils soient
    set urls (string replace -ra '&(si|drli|feature|pp)=[^&]*' '' -- $urls)
    set urls (string replace -r '\?(si|drli|feature|pp)=[^&]*&' '?' -- $urls)
    set urls (string replace -r '\?(si|drli|feature|pp)=[^&]*$' '' -- $urls)

    # Chaîne nue (@Artiste ou /channel/UC…) → onglet Releases (albums/EP/singles)
    set urls (string replace -r '^(https?://(www\.)?youtube\.com/(@|channel/)[^/?#]+)/?$' '$1/releases' -- $urls)

    # --- Onglet Releases présent ? À défaut (chaîne Topic), passe par YouTube Music
    set -l final
    for u in $urls
        # Pas un onglet Releases : transmis tel quel
        if not string match -qr '^https?://(www\.)?youtube\.com/(@|channel/)[^/?#]+/releases$' -- $u
            set -a final $u
            continue
        end

        # Sonde légère : une seule entrée suffit à prouver que l'onglet existe
        if yt-dlp --flat-playlist -I 1 --print id -- $u >/dev/null 2>&1
            set -a final $u
            continue
        end

        # Repli : seul un ID UC… permet d'interroger YouTube Music
        set -l cid (string match -r 'UC[\w-]{22}' -- $u)
        if test -z "$cid"
            echo "ytdl : pas d'onglet Releases sur $u — donne l'URL /channel/UC… ou un .txt d'albums" >&2
            continue
        end
        if not command -q ytdl-albums
            echo "ytdl : ytdl-albums introuvable (lance install.fish depuis le dépôt) — $u ignoré" >&2
            continue
        end

        echo "ytdl : pas d'onglet Releases (chaîne Topic ?) → sorties via YouTube Music…" >&2
        # Ordre conservé (albums > EP > singles) : l'archive range les doublons dans l'album
        set -l albums (ytdl-albums $cid)
        echo "ytdl : "(count $albums)" sortie(s) trouvée(s)" >&2
        set -a final $albums
    end

    if test (count $final) -eq 0
        echo "ytdl : rien à télécharger" >&2
        return 1
    end

    yt-dlp --config-locations $conf $opts -- $final
end
