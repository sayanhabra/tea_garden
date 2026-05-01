# Tea Garden Architecture (Phase 1)

## Folder layout

```text
lib/
  app/
    app.dart
    di/
      providers.dart
    router/
      app_router.dart
  core/
    network/
      api_client.dart
      api_endpoints.dart
      api_exception.dart
      api_result.dart
      network_info.dart
    storage/
      local_storage.dart
    theme/
      app_theme.dart
  features/
    home/
      presentation/
        controllers/
        pages/
  shared/
```

## Rules

1. Keep UI inside `presentation/`.
2. Keep API calls inside `data/datasources/`.
3. Keep repository contracts in `domain/repositories/`.
4. Keep model parsing in `data/models/`.
5. UI should never call `Dio` directly.
6. All API methods should return `ApiResult<T>`.

## Next steps (Phase 2)

1. Add first real feature (`auth`) in full clean architecture style.
2. Move base URL to env-based config.
3. Add network interceptor for auth token and refresh flow.
4. Replace `DefaultNetworkInfo` with real connectivity checker.
