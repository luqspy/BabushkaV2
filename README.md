# Babushka!

Digital literacy, safety and companionship for Malaysian seniors.
CAT304 Group 42, Universiti Sains Malaysia.

| Folder | What's inside |
|--------|---------------|
| `app/` | Flutter app: Android/iOS (senior + caregiver) and Web (admin) |
| `supabase/` | Database migrations, row-level security, seed data, DB tests |
| `docs/` | [Implementation plan](docs/IMPLEMENTATION_PLAN.md), [setup guide](docs/SETUP.md), sprint reports |
| `.github/workflows/` | CI: Flutter analyze/test, migrations + RLS tests |

## Quick start

```powershell
npx supabase start                      # local backend (needs Docker Desktop)
cd app
flutter run --dart-define-from-file=env/local.json
```

Full instructions, demo accounts and troubleshooting: [docs/SETUP.md](docs/SETUP.md).

## Team

| Member | Module |
|--------|--------|
| Raza Momin (Leader) | Geofencing & Live Map |
| Luqmaan Hyder Bhat | Admin & Auth |
| Leena Khan | Courses & Learning |
| Parisa Abbas | Health Tracker |
| Numaan Hussain Suhaff | AI & Communications |
