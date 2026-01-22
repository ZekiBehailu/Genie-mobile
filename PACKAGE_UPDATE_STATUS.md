# Package Update Status & Strategy

**Date**: 1/17/2026  
**Status**: In Progress - Dependency Conflicts Identified

---

## Dependency Conflict Analysis

We've identified several dependency conflicts that prevent updating all packages at once:

### Conflict Chain 1: Riverpod 3.x + Freezed 3.x + Custom Lint
- **Riverpod 3.x** requires `riverpod_generator` 4.x
- **riverpod_generator 4.x** requires `freezed_annotation` 3.x
- **freezed_annotation 3.x** requires `analyzer` ^9.0.0
- **custom_lint** only supports `analyzer` up to ^8.0.0
- **Solution**: Remove `custom_lint` temporarily (dev dependency, not critical)

### Conflict Chain 2: Build Runner + Riverpod Generator
- **build_runner 2.10.5** conflicts with **riverpod_generator 4.x** due to analyzer/test_api version mismatches
- **Solution**: Keep `build_runner` at 2.4.13 for now, or wait for compatibility

### Conflict Chain 3: Riverpod Lint
- **riverpod_lint 3.x** requires Riverpod 3.x (good!)
- But **riverpod_lint 3.x** also requires `freezed_annotation` 3.x
- Which conflicts with `custom_lint` (see Chain 1)
- **Solution**: Remove `riverpod_lint` temporarily, or keep Riverpod at 2.x

---

## Recommended Update Strategy

### Option A: Full Update (Remove Conflicting Dev Dependencies)
**Risk**: Medium  
**Time**: 4-6 hours  
**Breaking Changes**: Yes (Riverpod 3.x, Freezed 3.x)

1. Remove `custom_lint` and `riverpod_lint` temporarily
2. Update all packages to latest:
   - Riverpod 3.x
   - Freezed 3.x
   - All other packages
3. Run code generation
4. Fix breaking changes
5. Re-add linting packages when compatible

**Pros**: All packages updated, latest features  
**Cons**: Lose linting temporarily

### Option B: Conservative Update (Keep Core at 2.x)
**Risk**: Low  
**Time**: 2-3 hours  
**Breaking Changes**: Minimal

1. Keep Riverpod at 2.6.1 (latest 2.x)
2. Keep Freezed at 2.5.2 (latest 2.x)
3. Update all other packages:
   - `flutter_secure_storage`: 9.2.4 → 10.0.0
   - `go_router`: 13.2.5 → 17.0.1
   - `share_plus`: 7.2.2 → 12.0.1
   - `flutter_dotenv`: 5.2.1 → 6.0.0
   - `sentry_flutter`: 8.14.2 → 9.10.0
   - `very_good_analysis`: 5.1.0 → 10.0.0
   - Minor updates: `build_runner`, `json_serializable`, etc.
4. Keep linting packages

**Pros**: Less breaking changes, keep linting  
**Cons**: Riverpod and Freezed stay at 2.x

### Option C: Hybrid Approach (Recommended)
**Risk**: Medium  
**Time**: 3-4 hours  
**Breaking Changes**: Moderate

1. **Phase 1**: Update non-conflicting packages (Option B, but skip Riverpod/Freezed)
2. **Phase 2**: Update Riverpod/Freezed separately after Phase 1 is stable
3. Remove linting packages only when updating Riverpod/Freezed

**Pros**: Incremental, safer  
**Cons**: Takes longer

---

## Current Recommendation: Option C (Hybrid)

Let's proceed with **Option C**:

1. ✅ Update packages that don't conflict (secure storage, go_router, share_plus, etc.)
2. ⏸️ Keep Riverpod/Freezed at 2.x for now
3. ⏸️ Keep linting packages
4. 🔄 Test thoroughly
5. 📝 Document what was updated
6. 🔮 Plan Riverpod 3.x migration separately (when we have more time)

---

## Packages That Can Be Updated Safely (No Conflicts)

These can be updated immediately:

- ✅ `flutter_secure_storage`: 9.2.4 → 10.0.0
- ✅ `go_router`: 13.2.5 → 17.0.1 (if not actively used)
- ✅ `share_plus`: 7.2.2 → 12.0.1
- ✅ `flutter_dotenv`: 5.2.1 → 6.0.0
- ✅ `sentry_flutter`: 8.14.2 → 9.10.0
- ✅ `very_good_analysis`: 5.1.0 → 10.0.0
- ✅ `build_runner`: 2.4.13 → 2.10.5 (if compatible)
- ✅ `json_serializable`: 6.8.0 → 6.11.4 (if compatible)

---

## Next Steps

1. Update safe packages first
2. Test app functionality
3. Document any breaking changes
4. Plan Riverpod 3.x migration for later (separate task)
