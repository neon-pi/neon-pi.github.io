# NeonPi : site web

C'est le site de téléchargement de NeonPi (Windows, Raspberry Pi, Android). Il est fait de pages statiques (HTML, CSS et un peu de JavaScript), sans rien à installer, et prévu pour **GitHub Pages**.

```
index.html, style.css, app.js, favicon.svg   la page
img/                                          captures d'écran
downloads/                                    fichiers à télécharger + SHA256SUMS.txt
publish.ps1                                   met à jour downloads/ après un nouveau build
.nojekyll                                     dit à GitHub de servir les fichiers tels quels
```

## Mettre le site en ligne (la première fois)

1. Sur [github.com](https://github.com), crée un dépôt **public** : bouton **New**, nom `neonpi`.
2. Envoie le **contenu** de ce dossier `site` (pas le dossier lui-même). Deux façons :
   - **Par le navigateur :** dans le dépôt, **Add file › Upload files**. Glisse tous les fichiers et dossiers de `site`, puis **Commit changes**. Chaque fichier doit faire moins de 25 Mo, et c'est le cas ici.
   - **Avec Git**, depuis ce dossier (remplace `TON-PSEUDO`) :

     ```powershell
     git init -b main
     ```
     ```powershell
     git add .
     ```
     ```powershell
     git commit -m "Site NeonPi 1.0.0"
     ```
     ```powershell
     git remote add origin https://github.com/TON-PSEUDO/neonpi.git
     ```
     ```powershell
     git push -u origin main
     ```
3. Dans le dépôt, va dans **Settings › Pages**. Sous **Source**, choisis **Deploy from a branch**, puis la branche `main` et le dossier `/ (root)`. Clique **Save**.
4. Après une à deux minutes, le site est en ligne à l'adresse **https://TON-PSEUDO.github.io/neonpi/**.

## Publier une nouvelle version

1. Reconstruis les logiciels (`build.ps1` de chaque dossier, `build_deb.py` pour le Pi).
2. Lance `.\publish.ps1`. Il recopie les fichiers dans `downloads/`, refait l'archive du Pi et celle des sources, puis met à jour les tailles et empreintes SHA-256 dans `index.html`.
3. Si le numéro de version change, remplace `1.0.0` dans `index.html`, dans `publish.ps1` et dans les noms de fichiers.
4. Renvoie les fichiers sur GitHub (upload, ou `git add .`, `git commit` et `git push`).

## Points importants

- **Licence GPLv3 :** la version Android dérive de Moonlight. L'archive `downloads/neonpi-source-1.0.0.zip` (lien « Code source » en bas de page) doit rester disponible tant que l'APK l'est.
- **Clé de signature :** `neonpi-android/keystore/` ne doit **jamais** être publiée. `publish.ps1` l'exclut de l'archive des sources.
- **Limites de GitHub :** 100 Mo maximum par fichier, et un site de 1 Go maximum. Si les fichiers grossissent, passe par les **Releases** GitHub et mets leurs liens dans `index.html`.
- **Version mise en avant :** le site détecte l'appareil du visiteur et met en avant la bonne version (Windows, Android, ou Linux pour le Pi).
