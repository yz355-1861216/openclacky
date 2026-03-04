# OpenClacky Platform API Documentation

## Base URL
```
https://your-domain.com/api/v1
```

## Authentication
All API endpoints use license key authentication. No separate API token is required.

---

## Endpoints

### 1. License Activation

Activates a license key on a specific device.

**Endpoint:** `POST /api/v1/licenses/activate`

**Request Body:**
```json
{
  "license_key": "XXXX-XXXX-XXXX-XXXX",
  "device_id": "unique-device-identifier",
  "device_info": {
    "os": "macOS",
    "version": "14.0",
    "hostname": "MacBook-Pro"
  }
}
```

**Success Response (200 OK):**
```json
{
  "status": "success",
  "message": "License activated successfully",
  "data": {
    "license_key": "XXXX-XXXX-XXXX-XXXX",
    "status": "active",
    "expires_at": "2025-12-31T23:59:59Z",
    "device_id": "unique-device-identifier",
    "device_limit": 5,
    "activated_devices": 1,
    "skills": [
      {
        "id": 123,
        "name": "My AI Skill",
        "version": "1.0.0",
        "encrypted": true,
        "checksum": "sha256hash..."
      }
    ],
    "decrypt_token": "base64-encoded-token"
  }
}
```

**Error Responses:**
- `400 Bad Request` - Missing required parameters
- `404 Not Found` - Invalid license key
- `403 Forbidden` - License expired or device limit reached
- `500 Internal Server Error` - Server error

---

### 2. Version Check & Update Discovery

Checks if newer versions of skills are available.

**Endpoint:** `POST /api/v1/licenses/check_version`

**Request Body:**
```json
{
  "license_key": "XXXX-XXXX-XXXX-XXXX",
  "device_id": "unique-device-identifier",
  "current_versions": {
    "123": "1.0.0",
    "456": "2.1.0"
  }
}
```

**Success Response (200 OK):**
```json
{
  "status": "success",
  "updates_available": true,
  "updates": [
    {
      "skill_id": 123,
      "name": "My AI Skill",
      "current_version": "1.0.0",
      "latest_version": "1.2.0",
      "checksum": "sha256hash...",
      "release_notes": "Bug fixes and improvements"
    }
  ],
  "license_status": "active",
  "expires_at": "2025-12-31T23:59:59Z"
}
```

**Error Responses:**
- `400 Bad Request` - Missing required parameters
- `404 Not Found` - Invalid license key
- `403 Forbidden` - Device not activated
- `500 Internal Server Error` - Server error

---

## Decrypt Token

The `decrypt_token` returned during activation is used to decrypt encrypted skill content. 

**Token Format:**
- Base64-encoded string containing: license_id, device_id, timestamp, and signature
- Should be included in subsequent skill download/decrypt requests
- Valid for the lifetime of the license

**Usage:**
```http
GET /api/v1/skills/123/download
Authorization: Bearer {decrypt_token}
```

---

## Error Handling

All error responses follow this format:
```json
{
  "status": "error",
  "message": "Descriptive error message"
}
```

---

## Rate Limiting

- License activation: 10 requests per minute per license key
- Version check: 60 requests per hour per device

---

## Best Practices

1. **Store decrypt token securely** - Use system keychain or encrypted storage
2. **Check for updates periodically** - Recommended: once per day
3. **Handle network errors gracefully** - Implement retry logic with exponential backoff
4. **Validate license on startup** - Verify activation before allowing app usage
5. **Track last_seen updates** - The API automatically updates device last_seen timestamp

---

## Example Client Flow

```
1. User enters license key in your app
   └─> POST /api/v1/licenses/activate

2. Store returned data securely:
   - license_key
   - decrypt_token
   - skills list
   - expires_at

3. On app startup:
   └─> POST /api/v1/licenses/check_version
   
4. If updates available:
   └─> Download and decrypt new skill versions

5. Decrypt skills using decrypt_token
   └─> Use token to decrypt encrypted skill content
```

---

## Migration Notes

This API is designed for OpenClacky client applications. The protocol supports:
- Multi-device activation with seat limits
- Automatic update discovery
- Encrypted skill distribution
- Device tracking and management

For client SDK implementations, refer to the official OpenClacky Client SDK repository.
