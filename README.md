# FieldOps

A Flutter field operations management application.

## Configuration

Para el funcionamiento de la aplicación, necesita crear un archivo `config.json` en la raíz del proyecto con las credenciales de Supabase:

```json
{
  "anonKey": "your_supabase_anon_key_here",
  "urlSupabase": "your_supabase_url_here"
}
```

**Nota:** El archivo `config.json` está incluido en `.gitignore` para proteger sus credenciales. No lo comparta públicamente.

## Build

Para compilar el APK en modo release, ejecute el siguiente comando:

```bash
flutter build apk --dart-define-from-file=config.json --release
```

## Desarrollo

Para ejecutar en modo desarrollo:

```bash
flutter run --dart-define-from-file=config.json
```
