# Riverpod 3.x Migration Strategy

**Date**: 1/17/2026  
**Status**: Planned  
**Complexity**: High  
**Estimated Time**: 4-6 hours

---

## Overview

Riverpod 3.x introduces significant API changes and breaking changes. This migration requires careful planning and testing. The main challenge is that Riverpod 3.x requires Freezed 3.x, which conflicts with current linting packages.

---

## Current State Analysis

### 🔍 What We're Migrating From

| Package | Current Version | Target Version | Status |
|---------|-----------------|----------------|--------|
| `flutter_riverpod` | 2.6.1 | 3.2.0 | Needs update |
| `hooks_riverpod` | 2.6.1 | 3.2.0 | Needs update |
| `riverpod_annotation` | 2.3.3 | 4.0.1 | Needs update |
| `riverpod_generator` | 2.3.9 | 4.0.2 | Needs update |
| `freezed` | 2.5.2 | 3.2.4 | Needs update |
| `freezed_annotation` | 2.4.1 | 3.1.0 | Needs update |

### 🚧 Blocking Issues

1. **Analyzer Version Conflict**
   - Freezed 3.x requires `analyzer` ^9.0.0
   - `custom_lint` only supports `analyzer` up to ^8.0.0
   - **Solution**: Temporarily remove `custom_lint`

2. **Code Generation Dependencies**
   - Riverpod 3.x generator requires Freezed 3.x
   - Build runner compatibility issues
   - **Solution**: Update all codegen packages together

---

## Migration Strategy

### Phase 1: Preparation (30 minutes)

#### 1.1 Backup Current State
```bash
# Create backup branch
git checkout -b riverpod-3x-migration-backup
git add .
git commit -m "Backup before Riverpod 3.x migration"
git checkout -b riverpod-3x-migration
```

#### 1.2 Remove Conflicting Packages
```yaml
# In pubspec.yaml, comment out:
# custom_lint: ^0.6.4
# riverpod_lint: ^2.3.10
```

#### 1.3 Update All Riverpod Packages
```yaml
dependencies:
  flutter_riverpod: ^3.2.0
  hooks_riverpod: ^3.2.0
  riverpod_annotation: ^4.0.1

dev_dependencies:
  riverpod_generator: ^4.0.2
  freezed: ^3.2.4
  freezed_annotation: ^3.1.0
  build_runner: ^2.10.5
```

---

### Phase 2: Breaking Changes Analysis (1 hour)

#### 2.1 Major API Changes in Riverpod 3.x

**StateNotifierProvider → NotifierProvider**
```dart
// Riverpod 2.x
final counterProvider = StateNotifierProvider<CounterNotifier, int>((ref) {
  return CounterNotifier();
});

class CounterNotifier extends StateNotifier<int> {
  CounterNotifier() : super(0);

  void increment() => state++;
}

// Riverpod 3.x
@riverpod
class CounterNotifier extends _$CounterNotifier {
  @override
  int build() => 0;

  void increment() => state++;
}
```

**AsyncNotifier Changes**
```dart
// Riverpod 2.x
class UserNotifier extends StateNotifier<AsyncValue<User>> {
  UserNotifier() : super(const AsyncLoading());
}

// Riverpod 3.x
@riverpod
class UserNotifier extends _$UserNotifier {
  @override
  FutureOr<User> build() async {
    return await fetchUser();
  }
}
```

**Provider Access Changes**
```dart
// Riverpod 2.x
final user = ref.watch(userProvider);

// Riverpod 3.x (same, but generated providers may change)
final user = ref.watch(userProvider);
```

#### 2.2 Freezed 3.x Breaking Changes

**Generated Code Changes**
- Constructor parameters may change
- Union types may have different APIs
- `copyWith` method signatures may change

**Migration Required**
- All `@freezed` classes need regeneration
- Check for compilation errors after generation
- Update any code that uses generated classes

---

### Phase 3: Code Migration (2-3 hours)

#### 3.1 Update Provider Definitions

**File: `lib/state/app_providers.dart`**
```dart
// BEFORE (Riverpod 2.x)
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);

final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});

// AFTER (Riverpod 3.x)
@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() => ThemeMode.system;

  void setThemeMode(ThemeMode mode) => state = mode;
}

@riverpod
class AppStateNotifier extends _$AppStateNotifier {
  @override
  AppState build() => const AppState();

  // ... methods
}
```

**File: `lib/state/user_providers.dart`**
```dart
// BEFORE (Riverpod 2.x)
final userStateProvider = StateNotifierProvider<UserStateNotifier, UserState>((ref) {
  return UserStateNotifier();
});

// AFTER (Riverpod 3.x)
@riverpod
class UserStateNotifier extends _$UserStateNotifier {
  @override
  UserState build() => const UserState();

  // ... methods
}
```

#### 3.2 Update Collection Providers

**File: `lib/features/collections/providers/collection_provider.dart`**
```dart
// BEFORE (Riverpod 2.x)
final collectionProvider = StateNotifierProvider<CollectionNotifier, CollectionState>((ref) {
  return CollectionNotifier();
});

// AFTER (Riverpod 3.x)
@riverpod
class CollectionNotifier extends _$CollectionNotifier {
  @override
  CollectionState build() => const CollectionState();

  // ... methods
}
```

**File: `lib/features/collections/providers/collection_items_provider.dart`**
```dart
// BEFORE (Riverpod 2.x)
final listItemsProvider = AutoDisposeAsyncNotifierProviderFamily<
    ListItemsController,
    ListItemsResponse,
    String>(ListItemsController.new);

// AFTER (Riverpod 3.x)
@riverpod
class ListItemsController extends _$ListItemsController {
  @override
  Future<ListItemsResponse> build(String key) async {
    // Parse key and fetch data
    final parts = key.split('|');
    final listId = parts[0];
    final collectionId = parts.length > 1 ? parts[1] : '';

    return await ref.watch(collectionItemsServiceProvider).fetchListItems(
      listId: listId,
      collectionId: collectionId.isEmpty ? null : collectionId,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
```

#### 3.3 Update Features Providers

**File: `lib/features/saves/application/sort_provider.dart`**
```dart
// BEFORE (Riverpod 2.x)
final sortOptionProvider = StateProvider<SortOption>((ref) => SortOption.newest);

// AFTER (Riverpod 3.x)
@riverpod
class SortOptionNotifier extends _$SortOptionNotifier {
  @override
  SortOption build() => SortOption.newest;

  void setSortOption(SortOption option) => state = option;
}
```

---

### Phase 4: Code Generation & Fixes (1 hour)

#### 4.1 Run Code Generation
```bash
# Clean and regenerate
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

#### 4.2 Fix Compilation Errors

**Common Issues to Fix:**

1. **Provider Access Changes**
```dart
// BEFORE
final user = ref.read(userStateProvider);

// AFTER (may need adjustment based on generated code)
final user = ref.read(userStateProvider);
```

2. **Freezed Class Changes**
```dart
// Check generated copyWith methods
// Update any custom extensions
```

3. **AsyncNotifier Changes**
```dart
// Update AsyncNotifier implementations
// Check state access patterns
```

#### 4.3 Update Main.dart
```dart
// BEFORE
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionService.init();

  runApp(
    const ProviderScope(
      child: GenieApp(),
    ),
  );
}

// AFTER (same - ProviderScope still works)
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionService.init();

  runApp(
    const ProviderScope(
      child: GenieApp(),
    ),
  );
}
```

---

### Phase 5: Testing & Validation (1 hour)

#### 5.1 Run Tests
```bash
flutter test
```

#### 5.2 Manual Testing Checklist

- [ ] App launches without errors
- [ ] Login/logout works
- [ ] Navigation works
- [ ] State management works (providers)
- [ ] API calls work
- [ ] Forms work
- [ ] Session persistence works
- [ ] Collection features work
- [ ] No console errors

#### 5.3 Performance Testing
- [ ] Check for memory leaks
- [ ] Verify provider disposal works
- [ ] Test app responsiveness

---

### Phase 6: Cleanup & Documentation (30 minutes)

#### 6.1 Restore Linting Packages
```yaml
# Add back linting packages
custom_lint: ^0.8.1
riverpod_lint: ^3.1.2
```

#### 6.2 Update Documentation
- Update README with new Riverpod patterns
- Document any breaking changes
- Update code examples

#### 6.3 Final Commit
```bash
git add .
git commit -m "Migrate to Riverpod 3.x ecosystem

- Updated all Riverpod packages to 3.x
- Updated Freezed to 3.x
- Migrated StateNotifierProvider to NotifierProvider pattern
- Updated AsyncNotifier implementations
- Regenerated all code
- Fixed breaking changes"
```

---

## Risk Mitigation

### 🛡️ Contingency Plans

1. **Rollback Plan**
   - Keep backup branch
   - Can revert to Riverpod 2.x if needed

2. **Staged Rollout**
   - Test on development first
   - Feature flags for risky changes
   - Gradual rollout to production

3. **Breaking Change Handling**
   - Document all breaking changes
   - Update team communication
   - Provide migration guide for team

### ⚠️ Known Risks

1. **Generated Code Changes**
   - Freezed 3.x may change generated APIs
   - May require manual fixes

2. **Provider Access Patterns**
   - Some `ref.watch`/`ref.read` calls may need updates
   - Async provider patterns may change

3. **Testing Coverage**
   - May need to update existing tests
   - Integration tests may fail

---

## Time Estimate Breakdown

- **Phase 1**: Preparation (30 min)
- **Phase 2**: Analysis (1 hour)
- **Phase 3**: Code Migration (2-3 hours)
- **Phase 4**: Code Generation & Fixes (1 hour)
- **Phase 5**: Testing & Validation (1 hour)
- **Phase 6**: Cleanup & Documentation (30 min)

**Total**: 6-7 hours

---

## Success Criteria

- ✅ App compiles without errors
- ✅ All tests pass
- ✅ Manual testing checklist complete
- ✅ No performance regressions
- ✅ Linting packages restored
- ✅ Documentation updated

---

## Alternative Approaches

### Option A: Gradual Migration (Recommended)
- Migrate one feature at a time
- Test each migration separately
- Less risky, but takes longer

### Option B: Big Bang Migration (Higher Risk)
- Migrate everything at once
- Faster, but riskier
- Requires more testing

### Option C: Hybrid (Chosen)
- Migrate providers systematically
- Test after each major change
- Balance speed and safety

---

## Resources

- [Riverpod 3.x Migration Guide](https://riverpod.dev/docs/migration/3.0)
- [Freezed 3.x Migration Guide](https://pub.dev/packages/freezed/changelog)
- [Riverpod Community Discord](https://discord.gg/BbumVj2)
- [Flutter Riverpod Documentation](https://riverpod.dev/)

---

## Next Steps

1. **Schedule migration session** - Block 6-7 hours
2. **Create feature branch** - `feature/riverpod-3x-migration`
3. **Follow phases sequentially** - Don't skip steps
4. **Test thoroughly** - Especially state management
5. **Document everything** - For future reference

---

**Note**: This is a significant migration. Consider doing it during a maintenance window with team availability for support.