# Geospatial gRPC Standard Specification

**Version**: 0.1.0 (Preview)
**Status**: Draft
**Authors**: Honua Project Contributors
**Date**: March 2026

## Abstract

This specification defines a comprehensive gRPC-based protocol for geospatial data services, providing a modern, high-performance, and vendor-neutral standard for spatial data operations. The protocol addresses the current fragmentation in geospatial service interfaces by establishing a unified, typed, and efficient communication standard.

## Table of Contents

1. [Introduction](#1-introduction)
2. [Architecture](#2-architecture)
3. [Core Services](#3-core-services)
4. [Data Types](#4-data-types)
5. [Spatial Operations](#5-spatial-operations)
6. [Authentication & Authorization](#6-authentication--authorization)
7. [Real-time Collaboration](#7-real-time-collaboration)
8. [Performance Considerations](#8-performance-considerations)
9. [Conformance Requirements](#9-conformance-requirements)
10. [Implementation Guidelines](#10-implementation-guidelines)
11. [Future Extensions](#11-future-extensions)

## 1. Introduction

### 1.1 Motivation

The geospatial industry has long suffered from fragmented, vendor-specific protocols that create lock-in and limit interoperability. Traditional approaches using REST APIs with JSON/XML payloads are inefficient for large spatial datasets and lack strong typing.

This specification addresses these limitations by defining:

- **High-performance binary protocol** optimized for spatial data
- **Strongly-typed interface definitions** preventing runtime errors
- **Streaming capabilities** for large dataset handling
- **Real-time collaboration features** for modern workflows
- **Vendor-neutral specification** preventing lock-in

### 1.2 Scope

This standard covers:

- **Feature Services**: CRUD operations on spatial features
- **Map Services**: Tile generation and map rendering
- **Geometry Services**: Spatial operations and projections
- **Collaboration Services**: Real-time multi-user editing
- **Administrative Services**: Service discovery and management

Out of scope:
- Raster data processing (addressed in future extensions)
- Complex spatial analysis (delegated to specialized services)
- Visualization and symbolization (implementation-specific)

### 1.3 Design Principles

1. **Performance First**: Binary protocol with efficient spatial data encoding
2. **Type Safety**: Strong typing eliminates runtime errors
3. **Streaming Support**: Handle large datasets without memory constraints
4. **Extensibility**: Protocol versioning and extension mechanisms
5. **Vendor Neutrality**: No vendor-specific dependencies or assumptions

## 2. Architecture

### 2.1 Service Organization

The protocol is organized into service domains:

```
geospatial.v1
├── FeatureService      # Feature CRUD and querying
├── MapService          # Map rendering and tiles
├── GeometryService     # Spatial operations
└── CatalogService      # Service discovery

collaboration.v1
├── SessionService      # Multi-user sessions
├── OperationService    # Operational transforms
└── PresenceService     # User presence tracking

admin.v1
├── AuthService         # Authentication
├── MonitoringService   # Health and metrics
└── ConfigService       # Configuration management
```

### 2.2 Protocol Buffer Schema

All services use Protocol Buffers v3 with:
- **Consistent naming conventions** (snake_case for fields, PascalCase for messages)
- **Comprehensive field documentation** for all public interfaces
- **Backward compatibility guarantees** within major versions
- **Deprecation policies** for evolving APIs

### 2.3 Transport Layer

- **Primary**: HTTP/2 with gRPC
- **Fallback**: gRPC-Web for browser compatibility
- **Security**: TLS 1.3+ required for production
- **Compression**: gzip/brotli support recommended

## 3. Core Services

### 3.1 Feature Service

The `FeatureService` provides complete CRUD operations for spatial features.

#### 3.1.1 Query Operations

```protobuf
rpc QueryFeatures(QueryFeaturesRequest) returns (QueryFeaturesResponse);
rpc QueryFeaturesStream(QueryFeaturesRequest) returns (stream FeaturePage);
```

**Features:**
- Spatial filtering with 12 spatial relationship types
- Attribute filtering with SQL-like where clauses
- Field selection for optimized payloads
- Pagination for large result sets
- Streaming for memory-efficient processing

**Example Query:**
```protobuf
message QueryFeaturesRequest {
  string service_id = 1;
  int32 layer_id = 2;

  SpatialFilter spatial_filter = 3;
  string where_clause = 4;
  repeated string out_fields = 5;

  PaginationOptions pagination = 6;
  bool return_geometry = 7;
  SpatialReference out_spatial_reference = 8;
}
```

#### 3.1.2 Edit Operations

```protobuf
rpc ApplyEdits(ApplyEditsRequest) returns (ApplyEditsResponse);
```

**Features:**
- Batch operations for efficiency
- Transaction support with rollback capability
- Optimistic concurrency control
- Change tracking for audit trails

### 3.2 Map Service

The `MapService` handles map rendering and tile generation.

```protobuf
rpc GetTile(GetTileRequest) returns (Tile);
rpc ExportMap(ExportMapRequest) returns (MapImage);
rpc Identify(IdentifyRequest) returns (IdentifyResponse);
```

**Supported Tile Formats:**
- **Raster**: PNG, JPEG, WebP
- **Vector**: MVT (Mapbox Vector Tiles)
- **Mixed**: Hybrid raster/vector tiles

### 3.3 Geometry Service

Spatial operations and coordinate transformations:

```protobuf
rpc ProjectGeometry(ProjectGeometryRequest) returns (ProjectGeometryResponse);
rpc BufferGeometry(BufferGeometryRequest) returns (BufferGeometryResponse);
rpc SpatialRelationship(SpatialRelationshipRequest) returns (SpatialRelationshipResponse);
```

## 4. Data Types

### 4.1 Geometry Types

Following OGC Simple Features specification with gRPC-optimized encoding:

```protobuf
message Geometry {
  oneof geometry_type {
    Point point = 1;
    LineString line_string = 2;
    Polygon polygon = 3;
    MultiPoint multi_point = 4;
    MultiLineString multi_line_string = 5;
    MultiPolygon multi_polygon = 6;
    GeometryCollection geometry_collection = 7;
  }

  SpatialReference spatial_reference = 8;
  optional double z_min = 9;
  optional double z_max = 10;
  optional double m_min = 11;
  optional double m_max = 12;
}
```

### 4.2 Spatial Reference Systems

```protobuf
message SpatialReference {
  oneof definition {
    int32 wkid = 1;           // Well-Known ID (EPSG codes)
    string wkt = 2;           // Well-Known Text
    string proj4 = 3;         // PROJ4 definition
  }
}
```

### 4.3 Feature Representation

```protobuf
message Feature {
  string object_id = 1;
  optional string global_id = 2;

  Geometry geometry = 3;
  map<string, AttributeValue> attributes = 4;

  optional int64 version = 5;
  optional google.protobuf.Timestamp created_date = 6;
  optional google.protobuf.Timestamp modified_date = 7;
}
```

## 5. Spatial Operations

### 5.1 Spatial Relationships

The protocol supports 12 spatial relationship types:

- `INTERSECTS`
- `CONTAINS`
- `CROSSES`
- `ENVELOPE_INTERSECTS`
- `INDEX_INTERSECTS`
- `OVERLAPS`
- `TOUCHES`
- `WITHIN`
- `DISJOINT`
- `EQUALS`
- `COVERS`
- `COVERED_BY`

### 5.2 Spatial Filters

```protobuf
message SpatialFilter {
  Geometry geometry = 1;
  SpatialRelationship relationship = 2;
  optional double buffer_distance = 3;
  optional DistanceUnit buffer_unit = 4;
}
```

### 5.3 Coordinate Transformations

All geometric operations support on-the-fly coordinate transformations:

```protobuf
message ProjectGeometryRequest {
  repeated Geometry geometries = 1;
  SpatialReference input_sr = 2;
  SpatialReference output_sr = 3;
  optional TransformationMethod method = 4;
}
```

## 6. Authentication & Authorization

### 6.1 Authentication Methods

The protocol supports multiple authentication mechanisms:

1. **API Key**: Simple token-based authentication
2. **OAuth 2.0/OIDC**: Modern federated authentication
3. **Mutual TLS**: Certificate-based authentication
4. **Custom**: Extensible authentication framework

### 6.2 Authorization Model

Fine-grained permissions using hierarchical scopes:

- **Service-level**: Access to entire service
- **Layer-level**: Access to specific layers
- **Feature-level**: Row-level security
- **Operation-level**: Read, write, delete permissions

```protobuf
message AuthContext {
  string user_id = 1;
  repeated string roles = 2;
  repeated Permission permissions = 3;
  map<string, string> claims = 4;
}
```

## 7. Real-time Collaboration

### 7.1 Operational Transforms

The collaboration system implements Operational Transform (OT) algorithms for conflict-free collaborative editing:

```protobuf
message Operation {
  string operation_id = 1;
  string user_id = 2;
  OperationType type = 3;

  VectorClock vector_clock = 4;
  bytes operation_data = 5;

  google.protobuf.Timestamp timestamp = 6;
}
```

### 7.2 Presence Awareness

Real-time user presence tracking:

```protobuf
message PresenceUpdate {
  string user_id = 1;
  string session_id = 2;

  optional CursorPosition cursor = 3;
  repeated string selected_features = 4;
  ViewportBounds viewport = 5;

  PresenceStatus status = 6;
}
```

## 8. Performance Considerations

### 8.1 Protocol Optimization

- **Binary encoding** reduces payload size by 60-80% vs JSON
- **Connection multiplexing** allows multiple concurrent operations
- **Header compression** reduces overhead
- **Flow control** prevents memory exhaustion

### 8.2 Spatial Data Optimization

- **Coordinate precision** configurable based on use case
- **Geometry simplification** for appropriate zoom levels
- **Spatial indexing** hints for query optimization
- **Compression** for large geometry collections

### 8.3 Streaming Patterns

```protobuf
// Server streaming for large datasets
rpc QueryFeaturesStream(QueryFeaturesRequest) returns (stream FeaturePage);

// Bidirectional streaming for real-time collaboration
rpc CollaborateStream(stream Operation) returns (stream OperationResult);

// Client streaming for bulk uploads
rpc BulkInsert(stream FeatureBatch) returns (BulkInsertResponse);
```

## 9. Conformance Requirements

### 9.1 Mandatory Features

All implementations MUST support:

- Basic CRUD operations via FeatureService
- Standard geometry types (Point, LineString, Polygon)
- WGS84 coordinate system (EPSG:4326)
- Authentication (at minimum API key)
- Error handling with standard status codes

### 9.2 Optional Features

Implementations MAY support:

- Real-time collaboration services
- Advanced spatial operations
- Custom coordinate systems
- Raster data services

### 9.3 Conformance Testing

A comprehensive test suite validates:

- Protocol compliance
- Data type correctness
- Error handling behavior
- Performance benchmarks

## 10. Implementation Guidelines

### 10.1 Server Implementation

```go
// Go example
type FeatureServer struct {
    geospatial.UnimplementedFeatureServiceServer
    db *spatial.Database
}

func (s *FeatureServer) QueryFeatures(
    ctx context.Context,
    req *geospatial.QueryFeaturesRequest,
) (*geospatial.QueryFeaturesResponse, error) {
    // Implementation
}
```

### 10.2 Client Implementation

```typescript
// TypeScript example
import { FeatureServiceClient } from '@geospatial/grpc-standard';

const client = new FeatureServiceClient('https://api.example.com');

const response = await client.queryFeatures({
  serviceId: 'my-service',
  layerId: 1,
  whereClause: 'population > 100000'
});
```

### 10.3 Error Handling

Standard gRPC status codes with spatial-specific error details:

```protobuf
message SpatialError {
  SpatialErrorCode code = 1;
  string message = 2;
  optional Geometry error_geometry = 3;
  repeated string affected_features = 4;
}
```

## 11. Future Extensions

### 11.1 Planned Enhancements

- **Raster Services**: Imagery and elevation data
- **Analysis Services**: Complex spatial analysis operations
- **Workflow Services**: Automated geospatial processing pipelines
- **IoT Integration**: Real-time sensor data streaming

### 11.2 Protocol Evolution

- **Backward compatibility** within major versions
- **Deprecation lifecycle** for obsolete features
- **Extension mechanisms** for vendor-specific features
- **Community governance** for future development

---

## References

1. **OGC Simple Features**: ISO 19125-1:2004
2. **gRPC Protocol**: https://grpc.io/docs/what-is-grpc/
3. **Protocol Buffers**: https://developers.google.com/protocol-buffers
4. **OAuth 2.0**: RFC 6749
5. **Operational Transforms**: https://en.wikipedia.org/wiki/Operational_transformation

---

**Copyright © 2026 Geospatial gRPC Standard Contributors. Licensed under Apache 2.0.**