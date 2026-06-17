# GitHub setup pentru PetMatch

## Varianta simplă: upload ZIP în GitHub

1. Intră pe github.com și autentifică-te.
2. Click pe **+** din dreapta sus.
3. Alege **New repository**.
4. Repository name:

```text
pet-match
```

5. Alege **Private** la început.
6. Nu bifa `Add a README file`, pentru că arhiva are deja README.
7. Click **Create repository**.
8. Pe pagina repo-ului, click **uploading an existing file**.
9. Dezarhivează local arhiva primită.
10. Trage toate fișierele și folderele în GitHub upload.
11. Commit message:

```text
Initial PetMatch Flutter foundation
```

12. Click **Commit changes**.

## Varianta recomandată: Git din terminal

În folderul dezarhivat:

```bash
git init
git add .
git commit -m "Initial PetMatch Flutter foundation"
git branch -M main
git remote add origin https://github.com/USERNAME/pet-match.git
git push -u origin main
```

## După clonare locală

```bash
flutter create . --platforms=android,ios
flutter pub get
cp .env.example .env
flutter run
```

Pe Windows PowerShell:

```powershell
flutter create . --platforms=android,ios
flutter pub get
Copy-Item .env.example .env
flutter run
```
