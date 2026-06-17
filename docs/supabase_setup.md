# Supabase setup pentru PetMatch v0.1

## 1. Creează proiect Supabase

1. Intră în Supabase Dashboard.
2. Click **New project**.
3. Alege organizația.
4. Project name: `pet-match`.
5. Setează o parolă puternică pentru database.
6. Region: cât mai aproape de România / Europa.
7. Click **Create new project**.

## 2. Rulează schema SQL

1. Deschide proiectul Supabase.
2. Mergi la **SQL Editor**.
3. Creează un query nou.
4. Copiază tot conținutul din:

```text
supabase/migrations/0001_initial_schema.sql
```

5. Click **Run**.

Scriptul creează:

- tabelele principale
- enum-urile
- bucket-ul `pet-photos`
- trigger pentru profil după signup
- RLS policies
- storage policies

## 3. Verifică tabelele

În **Table Editor**, trebuie să vezi:

- `profiles`
- `user_entitlements`
- `pets`
- `pet_photos`
- `swipes`
- `matches`
- `messages`
- `reports`
- `blocked_users`

## 4. Verifică bucket-ul de poze

În **Storage**, trebuie să vezi bucket-ul:

```text
pet-photos
```

Bucket-ul este public pentru citire, dar upload-ul este permis doar în folderul userului autentificat.

Structura recomandată pentru upload:

```text
{user_id}/{pet_id}/{filename}.jpg
```

## 5. Ia valorile pentru `.env`

În Supabase Dashboard:

1. Mergi la **Project Settings**.
2. Mergi la **API**.
3. Copiază:
   - Project URL
   - publishable key / anon public key

În proiectul Flutter creează `.env` din `.env.example` și completează:

```env
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-publishable-or-anon-key
```

Nu folosi niciodată `service_role key` în aplicația mobilă.

## 6. Auth settings recomandate pentru început

În Supabase > Authentication:

- Email provider: enabled
- Confirm email: poți lăsa OFF pentru testare locală rapidă
- Pentru producție: ON

## 7. Cum faci primul admin

După ce creezi un cont din aplicație, mergi în SQL Editor și rulează:

```sql
update public.profiles
set role = 'admin'
where id = 'USER_UUID_AICI';
```

Găsești `USER_UUID_AICI` în Authentication > Users.
