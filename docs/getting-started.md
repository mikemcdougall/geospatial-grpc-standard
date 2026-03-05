# Getting Started with Geospatial gRPC Standard

## Quick Start

### 1. Using Buf (Recommended)

```bash
# Install Buf
brew install bufbuild/buf/buf

# Create your project
mkdir my-geospatial-app
cd my-geospatial-app

# Initialize buf configuration
cat > buf.yaml << EOF
version: v1
deps:
  - buf.build/geospatial/standard
  - buf.build/googleapis/googleapis
EOF

# Generate code
buf generate
```

### 2. Language-Specific Examples

#### TypeScript/JavaScript

```bash
# Install dependencies
npm install @grpc/grpc-js @grpc/proto-loader

# Generate TypeScript definitions
buf generate --template buf.gen.yaml
```

```typescript
import { FeatureServiceClient } from './gen/geospatial/v1/feature_service';
import { credentials } from '@grpc/grpc-js';

// Create client
const client = new FeatureServiceClient(
  'your-server.com:443',
  credentials.createSsl()
);

// Query features
const response = await client.queryFeatures({
  serviceId: 'my-service',
  layerId: 1,
  whereClause: 'population > 100000'
});

console.log(`Found ${response.features.length} features`);
```

#### Python

```bash
# Install dependencies
pip install grpcio grpcio-tools

# Generate Python code
python -m grpc_tools.protoc \
  --python_out=. \
  --grpc_python_out=. \
  geospatial/v1/feature_service.proto
```

```python
import grpc
from geospatial.v1 import feature_service_pb2_grpc as fs_grpc
from geospatial.v1 import feature_service_pb2 as fs_pb2

# Create client
channel = grpc.secure_channel(
    'your-server.com:443',
    grpc.ssl_channel_credentials()
)
client = fs_grpc.FeatureServiceStub(channel)

# Query features
request = fs_pb2.QueryFeaturesRequest(
    service_id='my-service',
    layer_id=1,
    where_clause='population > 100000'
)

response = client.QueryFeatures(request)
print(f"Found {len(response.features)} features")
```

#### Go

```bash
# Install dependencies
go mod init my-geospatial-app
go get google.golang.org/grpc
go get google.golang.org/protobuf
```

```go
package main

import (
    "context"
    "crypto/tls"

    "google.golang.org/grpc"
    "google.golang.org/grpc/credentials"

    pb "github.com/geospatial-grpc/standard/gen/go/geospatial/v1"
)

func main() {
    // Create secure connection
    creds := credentials.NewTLS(&tls.Config{})
    conn, err := grpc.Dial("your-server.com:443", grpc.WithTransportCredentials(creds))
    if err != nil {
        panic(err)
    }
    defer conn.Close()

    // Create client
    client := pb.NewFeatureServiceClient(conn)

    // Query features
    response, err := client.QueryFeatures(context.Background(), &pb.QueryFeaturesRequest{
        ServiceId:   "my-service",
        LayerId:     1,
        WhereClause: "population > 100000",
    })

    if err != nil {
        panic(err)
    }

    fmt.Printf("Found %d features\n", len(response.Features))
}
```

#### .NET

```bash
# Add packages
dotnet add package Grpc.Net.Client
dotnet add package Google.Protobuf
dotnet add package Grpc.Tools
```

```csharp
using Grpc.Net.Client;
using Geospatial.V1;

// Create client
using var channel = GrpcChannel.ForAddress("https://your-server.com:443");
var client = new FeatureService.FeatureServiceClient(channel);

// Query features
var request = new QueryFeaturesRequest
{
    ServiceId = "my-service",
    LayerId = 1,
    WhereClause = "population > 100000"
};

var response = await client.QueryFeaturesAsync(request);
Console.WriteLine($"Found {response.Features.Count} features");
```

## Core Concepts

### Services

- **FeatureService**: CRUD operations on spatial features
- **MapService**: Map rendering and tile generation
- **GeometryService**: Spatial operations and projections
- **CollaborationService**: Real-time multi-user editing

### Data Types

- **Feature**: Spatial object with geometry and attributes
- **Geometry**: Spatial shapes (Point, LineString, Polygon, etc.)
- **SpatialReference**: Coordinate system definitions
- **AttributeValue**: Typed attribute values

### Common Patterns

#### Spatial Queries

```protobuf
// Query features within a bounding box
QueryFeaturesRequest {
  service_id: "my-service"
  layer_id: 1
  spatial_filter: {
    geometry: {
      polygon: {
        rings: [{
          points: [
            {x: -122.5, y: 37.7},
            {x: -122.3, y: 37.7},
            {x: -122.3, y: 37.9},
            {x: -122.5, y: 37.9},
            {x: -122.5, y: 37.7}
          ]
        }]
      }
    }
    relationship: INTERSECTS
  }
}
```

#### Streaming Large Datasets

```typescript
// Use streaming for large result sets
const stream = client.queryFeaturesStream(request);

for await (const page of stream) {
  for (const feature of page.features) {
    // Process feature
    console.log(`Feature ${feature.objectId}:`, feature.attributes);
  }
}
```

#### Batch Operations

```python
# Apply multiple edits in a single transaction
edits = fs_pb2.ApplyEditsRequest(
    service_id='my-service',
    layer_id=1,
    creates=[
        fs_pb2.Feature(
            geometry=fs_pb2.Geometry(point=fs_pb2.Point(x=-122.4, y=37.8)),
            attributes={'name': 'New Location', 'type': 'POI'}
        )
    ],
    updates=[
        fs_pb2.Feature(
            object_id='123',
            attributes={'status': 'updated'}
        )
    ],
    deletes=['456', '789']
)

result = client.ApplyEdits(edits)
```

## Authentication

### API Key Authentication

```typescript
import { Metadata } from '@grpc/grpc-js';

const metadata = new Metadata();
metadata.add('x-api-key', 'your-api-key');

const response = await client.queryFeatures(request, { metadata });
```

### OAuth 2.0

```python
import grpc

# Add OAuth token to metadata
def auth_interceptor(method, request, callback, abort_callback, context):
    token = get_oauth_token()  # Your OAuth implementation
    context.set_invocation_metadata([('authorization', f'Bearer {token}')])
    return callback(request)

# Create channel with interceptor
interceptor = grpc.intercept_channel(channel, auth_interceptor)
client = fs_grpc.FeatureServiceStub(interceptor)
```

## Error Handling

```go
response, err := client.QueryFeatures(ctx, request)
if err != nil {
    // Check for specific gRPC status codes
    if st, ok := status.FromError(err); ok {
        switch st.Code() {
        case codes.NotFound:
            fmt.Println("Service or layer not found")
        case codes.PermissionDenied:
            fmt.Println("Access denied")
        case codes.InvalidArgument:
            fmt.Println("Invalid query parameters")
        default:
            fmt.Printf("Other error: %v\n", st.Message())
        }
    }
    return
}
```

## Performance Tips

### 1. Field Selection

```protobuf
// Only request fields you need
QueryFeaturesRequest {
  out_fields: ["name", "population", "area"]
  return_geometry: false  // Skip geometry if not needed
}
```

### 2. Pagination

```protobuf
// Use pagination for large datasets
QueryFeaturesRequest {
  pagination: {
    page_size: 1000
    page_token: "next_page_token"
  }
}
```

### 3. Streaming

```typescript
// Use streaming for memory efficiency
const stream = client.queryFeaturesStream(request);
// Process features as they arrive, don't load all into memory
```

### 4. Connection Reuse

```python
# Reuse channels across multiple requests
channel = grpc.secure_channel('server:443', grpc.ssl_channel_credentials())
client = fs_grpc.FeatureServiceStub(channel)

# Make multiple requests with same client
response1 = client.QueryFeatures(request1)
response2 = client.QueryFeatures(request2)
# ...

channel.close()  # Clean up when done
```

## Next Steps

1. **Explore the [Full Specification](specification.md)** for detailed protocol information
2. **Check [Reference Implementations](../reference-implementations/)** for complete examples
3. **Run [Conformance Tests](../conformance/)** to validate your implementation
4. **Join the [Community](https://community.geospatial-grpc.org)** for support and discussions

## Need Help?

- **Documentation**: [docs.geospatial-grpc.org](https://docs.geospatial-grpc.org)
- **GitHub Issues**: [Report bugs or feature requests](https://github.com/mikemcdougall/geospatial-grpc-standard/issues)
- **Discussions**: [Community Q&A](https://github.com/mikemcdougall/geospatial-grpc-standard/discussions)
- **Discord**: [Real-time chat](https://discord.gg/geospatial-grpc)