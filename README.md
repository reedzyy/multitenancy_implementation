# Multi-Tenant Architecture

## Overview

Implementation of a schema-based multi-tenancy architecture in a Rails application, enabling logical data isolation per tenant.
Each tenant operates within its own PostgreSQL schemas, with dynamic schema switching handled via custom middleware.

## Key Responsibilities

- Isolates tenant data using separate database schemas
- Dynamically switches schema per request
- Custom middleware for tenant resolution
- Tenant management API (creation, updates, configuration)
- Ensures secure and scalable multi-tenant environment

## API Endpoints

- Create a user: `POST /api/v1/users`
- Update tenant attributes: `PUT /api/v1/tenants/update_tenant_attributes`