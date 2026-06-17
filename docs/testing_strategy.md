# Testing strategy - PetMatch

## v0.1

Pentru fundație verificăm:

```bash
flutter analyze
flutter test
flutter run
```

Checklist manual:

- aplicația pornește
- Login screen apare primul
- butonul `Continuă demo` deschide Discover
- bottom navigation funcționează
- ecranele placeholder se deschid
- `.env` lipsă nu blochează aplicația demo
- `.env` complet inițializează Supabase

## v0.2

Vom adăuga teste pentru:

- register
- login
- logout
- creare automată profil în Supabase
- validări formular
- RLS pentru profil propriu

## Tipuri de teste pe termen lung

- unit tests pentru logică
- widget tests pentru componente Flutter
- integration tests pentru flow-uri reale
- SQL/RLS tests pentru securitate Supabase
- testare manuală pe Android/iOS real
- TestFlight și Google Play Internal Testing pentru beta
