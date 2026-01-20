# Package Update Strategy

**Date**: 1/17/2026  
**Status**: In Progress  
**Approach**: Phased updates with testing after each phase

---

## Overview

We have **37 outdated packages** to update, including several major version updates that will require code changes. This document outlines our strategy for safely updating all packages.

---

## Update Phases

### Phase 1: Low-Risk Updates (Minor/Patch Versions)
**Risk**: Low  
**Time**: 30 minutes  
**Testing**: Quick smoke test

These updates are backward-compatible and unlikely to break anything:

- `build_runner`: 2.4.13 → 2.10.5 (patch)
- `json_serializable`: 6.8.0 → 6.11.4 (patch)
- `custom_lint`: 0.6.4 → 0.8.1 (minor)
- `matcher`: 0.12.17 → 0.12.18 (patch)
- `meta`: 1.17.0 → 1.18.0 (patch)
- `characters`: 1.4.0 → 1.4.1 (patch)
- `rxdart`: 0.27.7 → 0.28.0 (minor)

**Action**: Update all at once, run `flutter pub get`, test app launch.

---

### Phase 2: Medium-Risk Updates (Major Versions - Low Impact)
**Risk**: Medium  
**Time**: 1-2 hours  
**Testing**: Full functionality test

These are major version updates but affect less critical parts of the app:

- `flutter_dotenv`: 5.2.1 → 6.0.0 (major - check API changes)
- `sentry_flutter`: 8.14.2 → 9.10.0 (major - check initialization)
- `share_plus`: 7.2.2 → 12.0.1 (major - 5 versions! Check API)
- `very_good_analysis`: 5.1.0 → 10.0.0 (major - linting rules)

**Action**: Update one at a time, check migration guides, test affected features.

---

### Phase 3: High-Risk Updates (Critical Dependencies)
**Risk**: High  
**Time**: 3-5 hours  
**Testing**: Comprehensive testing + code generation

These affect core functionality and will require code changes:

#### 3.1: Freezed Ecosystem
- `freezed`: 2.5.2 → 3.2.4 (major)
- `freezed_annotation`: 2.4.4 → 3.1.0 (major)

**Impact**: All `@freezed` classes need regeneration  
**Action**: 
1. Update packages
2. Run `flutter pub get`
3. Run `flutter pub run build_runner build --delete-conflicting-outputs`
4. Check for breaking changes in generated code
5. Test all models

#### 3.2: Flutter Secure Storage
- `flutter_secure_storage`: 9.2.4 → 10.0.0 (major)

**Impact**: Storage API might have changed  
**Action**:
1. Check migration guide
2. Update package
3. Test login/logout/session persistence
4. Verify tokens are stored correctly

#### 3.3: Riverpod Ecosystem (CRITICAL)
- `flutter_riverpod`: 2.6.1 → 3.2.0 (major)
- `hooks_riverpod`: 2.6.1 → 3.2.0 (major)
- `riverpod_annotation`: 2.6.1 → 4.0.1 (major - 2 versions!)
- `riverpod_generator`: 2.4.0 → 4.0.2 (major - 2 versions!)
- `riverpod_lint`: 2.3.10 → 3.1.2 (major)

**Impact**: 
- All providers need regeneration
- API changes in Riverpod 3.x
- `ref.watch`/`ref.read` might have changes
- `StateNotifierProvider` → `NotifierProvider` migration
- `AutoDisposeAsyncNotifierProviderFamily` API changes

**Action**:
1. Read Riverpod 3.x migration guide
2. Update all Riverpod packages together
3. Run `flutter pub get`
4. Run code generation: `flutter pub run build_runner build --delete-conflicting-outputs`
5. Fix breaking changes:
   - Update provider definitions
   - Fix `ref.watch`/`ref.read` usage
   - Update `StateNotifierProvider` → `NotifierProvider` if needed
   - Fix `AsyncNotifier` implementations
6. Test all screens that use providers
7. Test state management flows

#### 3.4: Go Router (If Used)
- `go_router`: 13.2.5 → 17.0.1 (major - 4 versions!)

**Impact**: 
- Currently using traditional Navigator (MaterialPageRoute)
- `router_template.dart` exists but may not be active
- If we migrate to go_router, significant refactoring needed

**Action**:
1. Check if go_router is actually used in main.dart
2. If NOT used: Update anyway for future use (low priority)
3. If used: Read go_router 17.x migration guide
4. Update routes configuration
5. Test all navigation flows

---

## Update Order

1. ✅ **Phase 1**: Low-risk updates (all at once)
2. ✅ **Phase 2**: Medium-risk updates (one at a time)
3. ✅ **Phase 3.1**: Freezed (before Riverpod)
4. ✅ **Phase 3.2**: Secure Storage
5. ✅ **Phase 3.3**: Riverpod (most critical)
6. ✅ **Phase 3.4**: Go Router (if needed)

---

## Testing Checklist

After each phase:

- [ ] App launches without errors
- [ ] Login/logout works
- [ ] Session persistence works
- [ ] Navigation works
- [ ] State management works (providers)
- [ ] API calls work
- [ ] Forms work
- [ ] No console errors

After Phase 3.3 (Riverpod):

- [ ] All screens load correctly
- [ ] Provider state updates work
- [ ] Async providers load data
- [ ] State persistence works
- [ ] No memory leaks (check with DevTools)

---

## Rollback Plan

If something breaks:

1. **Git**: We have version control - can revert
2. **Backup**: Keep old `pubspec.yaml` and `pubspec.lock`
3. **Incremental**: Update one package at a time if needed
4. **Documentation**: Note any breaking changes for future reference

---

## Expected Breaking Changes

### Riverpod 3.x
- `StateNotifierProvider` → `NotifierProvider` (new pattern)
- `AsyncNotifier` API changes
- Provider lifecycle changes
- Code generation changes

### Freezed 3.x
- Generated code format changes
- May require Dart SDK update

### Go Router 17.x
- Route configuration API changes
- Navigation API changes

---

## Time Estimate

- Phase 1: 30 minutes
- Phase 2: 1-2 hours
- Phase 3.1: 30 minutes
- Phase 3.2: 30 minutes
- Phase 3.3: 2-3 hours (most complex)
- Phase 3.4: 1 hour (if needed)

**Total**: 5-7 hours

---

## Notes

- Always run `flutter pub get` after updating `pubspec.yaml`
- Always run code generation after updating codegen packages
- Test incrementally - don't update everything at once
- Keep git commits small and focused per phase
- Document any workarounds or issues found
