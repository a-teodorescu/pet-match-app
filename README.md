# PetMatch v0.1

Aplicație mobilă Flutter pentru adopție animale, marketplace responsabil și matching pentru montă.

Aceasta este fundația proiectului:

- Flutter + Dart pentru aplicația mobilă iOS/Android
- Supabase pentru Auth, Postgres, Storage și RLS
- structură curată pe feature-uri
- navigație cu `go_router`
- temă UI pet-friendly
- ecrane placeholder pentru MVP
- migrare SQL inițială pentru Supabase

## Important

Arhiva conține codul aplicației și structura GitHub-ready. Pentru că folderele native `android/` și `ios/` sunt generate de Flutter și depind de versiunea SDK-ului tău, generează-le local după dezarhivare:

```bash
flutter create . --platforms=android,ios
flutter pub get
```

Asta va crea folderele native necesare pentru build pe Android/iOS fără să stricăm codul din `lib/`.

## Pornire locală

1. Instalează Flutter SDK.
2. Dezarhivează proiectul.
3. Deschide terminalul în folderul proiectului.
4. Rulează:

```bash
flutter create . --platforms=android,ios
flutter pub get
```

5. Copiază `.env.example` în `.env`:

```bash
cp .env.example .env
```

Pe Windows PowerShell:

```powershell
Copy-Item .env.example .env
```

6. Completează în `.env` valorile din Supabase:

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-publishable-or-anon-key
```

7. Rulează aplicația:

```bash
flutter run
```

## Testare

```bash
flutter analyze
flutter test
```

## Structură

```text
lib/
  app/
  core/
  features/
  shared/
supabase/
  migrations/
docs/
scripts/
```

## Următoarea versiune

`v0.2 - Auth & User Profile`

- register
- login
- logout
- profil user
- creare automată profil după înregistrare
- validări UI
- primele teste reale pentru auth
