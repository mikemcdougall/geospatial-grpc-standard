# Proto File Synchronization Strategy

## Challenge

How to maintain proto file consistency across multiple repositories without duplication while enabling independent development cycles.

## Current Repositories

1. **geospatial-grpc-standard** (this repo) - Canonical proto definitions
2. **honua-server** - Server implementation
3. **honua-js-sdk** - JavaScript client SDK
4. **honua-migrate** - Migration tooling
5. **Future**: honua-dotnet-sdk, honua-python-sdk, etc.

## Recommended Architecture

### 🎯 **Option A: Buf.build Registry (RECOMMENDED)**

**Central Registry Approach**:

```yaml
# geospatial-grpc-standard/buf.yaml
name: buf.build/geospatial/standard
deps:
  - buf.build/googleapis/googleapis

# honua-server/buf.yaml
deps:
  - buf.build/geospatial/standard:v0.1.0
  - buf.build/googleapis/googleapis

# honua-js-sdk/buf.yaml
deps:
  - buf.build/geospatial/standard:v0.1.0
```

**Benefits**:
- ✅ **Semantic versioning** with breaking change detection
- ✅ **Language-agnostic** code generation
- ✅ **Industry standard** approach used by major projects
- ✅ **Automatic dependency management**
- ✅ **No git submodules** complexity

**Workflow**:
```bash
# 1. Update standard
cd geospatial-grpc-standard
# Edit proto files
buf push

# 2. Update consumers
cd honua-server
# Update buf.yaml dependency version
buf generate

# 3. Automated in CI/CD
buf breaking --against 'buf.build/geospatial/standard:v0.1.0'
```

### **Option B: Git Submodules**

```bash
# honua-server/
git submodule add https://github.com/mikemcdougall/geospatial-grpc-standard.git proto-standard
```

**Issues**:
- ❌ Complex for developers (submodule update requirements)
- ❌ CI/CD complexity
- ❌ Version synchronization challenges

### **Option C: Package-based Distribution**

Publish generated code as NPM/NuGet packages:

```bash
# Auto-generated packages
npm install @geospatial/grpc-standard
dotnet add package GeospatialGrpc.Standard
pip install geospatial-grpc-standard
```

**Issues**:
- ❌ Requires maintaining multiple package repositories
- ❌ Code generation drift between languages

## Implementation Plan

### Phase 1: Establish Buf.build Registry ✅

1. **Setup buf.build account** for geospatial organization
2. **Configure geospatial-grpc-standard** with proper buf.yaml
3. **Initial push** of v0.1.0 to registry
4. **Documentation** for consumers

### Phase 2: Migrate Existing Repositories

1. **Update honua-server**:
   ```bash
   cd honua-server

   # Remove local proto files
   rm -rf proto/honua/v1/

   # Add buf dependency
   echo 'deps:
     - buf.build/geospatial/standard:v0.1.0' >> buf.yaml

   # Generate code
   buf generate

   # Update imports in Go code
   # From: honua/v1/feature_service.proto
   # To: geospatial/v1/feature_service.proto
   ```

2. **Update honua-js-sdk**:
   ```bash
   # Similar process for TypeScript
   buf generate
   # Update import paths
   ```

3. **Update honua-migrate**:
   ```bash
   # Add proto dependencies for code analysis
   buf generate
   ```

### Phase 3: Development Workflow

#### **Standard Evolution Workflow**:

```bash
# 1. Feature request in geospatial-grpc-standard
gh issue create --title "Add vector tile streaming"

# 2. RFC process for major changes
# Create RFC document
# Community review period

# 3. Implementation
git checkout -b feature/vector-tiles
# Edit proto files
# Add conformance tests
buf lint
buf breaking --against '.git#branch=main'

# 4. Release
# Merge to main
buf push --tag v0.2.0

# 5. Consumer updates
# Automatic PR creation or manual updates
# CI/CD validates compatibility
```

#### **Consumer Development Workflow**:

```bash
# honua-server development
cd honua-server

# Update proto dependency (when needed)
# Edit buf.yaml: buf.build/geospatial/standard:v0.2.0

# Regenerate code
buf generate

# Update implementation
# Build and test

# Commit changes
git add .
git commit -m "Update to geospatial standard v0.2.0"
```

### Phase 4: Automation & Tooling

1. **Automated Dependency Updates**:
   ```yaml
   # .github/workflows/update-proto-deps.yml
   name: Update Proto Dependencies
   on:
     schedule:
       - cron: '0 9 * * MON'  # Weekly Monday check

   jobs:
     update:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v3
         - name: Check for new standard versions
           run: buf beta registry tag list buf.build/geospatial/standard
         - name: Update and test
           run: |
             # Update buf.yaml
             buf generate
             make test
         - name: Create PR
           uses: peter-evans/create-pull-request@v4
   ```

2. **Breaking Change Detection**:
   ```yaml
   # Prevent accidental breaking changes
   - name: Check protocol compatibility
     run: |
       buf breaking --against 'buf.build/geospatial/standard:${{ env.CURRENT_VERSION }}'
   ```

3. **Multi-repo Testing**:
   ```yaml
   # Test changes against all consumer repos
   - name: Test honua-server compatibility
     run: |
       cd ../honua-server
       buf generate
       make test
   ```

## Migration Steps

### Immediate Actions

1. **[TODAY] Setup buf.build account**
   ```bash
   # Register geospatial organization
   buf beta registry organization create geospatial
   ```

2. **[TODAY] Configure this repo**
   ```bash
   # Already done ✅
   # buf.yaml and buf.gen.yaml created
   ```

3. **[TODAY] Initial push**
   ```bash
   buf push --tag v0.1.0
   ```

### Week 1: Update honua-server

1. **Backup current setup**
2. **Add buf dependency** to honua-server
3. **Update code generation**
4. **Test compatibility**
5. **Update imports** throughout codebase

### Week 2: Update client SDKs

1. **honua-js-sdk** migration
2. **honua-migrate** tool updates
3. **Future SDK** preparation

### Week 3: Automation

1. **CI/CD pipeline** integration
2. **Automated testing** across repos
3. **Documentation** updates

## Benefits of This Approach

### For Standard Development
- **Semantic versioning** prevents breaking changes
- **Community governance** through GitHub issues/PRs
- **OGC submission** ready with proper versioning
- **Industry adoption** easier with standard registry

### For Implementation Teams
- **Clear versioning** - know exactly what proto version you're using
- **Automatic updates** - CI/CD can detect new versions
- **Breaking change protection** - buf prevents compatibility issues
- **Language consistency** - same proto generates identical APIs

### For Ecosystem Growth
- **Easy adoption** - `buf generate` gets you started
- **Vendor neutral** - no Honua-specific dependencies
- **Standards compliance** - follows Protocol Buffer best practices
- **Future-proof** - supports protocol evolution

## Success Metrics

- **Zero proto duplication** across repositories
- **Sub-1-day update cycle** from standard to implementations
- **100% compatibility** across language bindings
- **5+ independent implementations** using the standard
- **OGC submission ready** by Q3 2026

This approach positions the geospatial-grpc-standard as the **canonical source of truth** while enabling rapid, safe evolution across the entire ecosystem.