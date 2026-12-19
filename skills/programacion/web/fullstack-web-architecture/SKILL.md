---
name: fullstack-web-architecture
description: >-
  Production full-stack web engineering guidelines for React 19, Next.js App Router, TypeScript,
  Tailwind CSS, REST/JSON API design, authentication, and automated testing (Vitest, Playwright).
  Use when architecting, building, refactoring, or debugging modern web applications, API routes,
  or server/client data flows.
---

# Full-Stack Web Architecture

## 1. React & Next.js App Router Principles

- **Server Components First**: Keep components as React Server Components (RSC) by default. Add `'use client'` only at the smallest leaf that needs state, effects, browser APIs, or event handlers.
- **No Waterfall Fetching**: Fetch independent data in parallel (`Promise.all`) inside Server Components or route loaders; use `<Suspense>` boundaries for streaming slow sections.
- **Type Safety End-to-End**: Enable `strict: true` in `tsconfig.json`. Validate all external inputs (route params, query strings, request bodies, env vars) with Zod or Valibot at the boundary.
- **State Placement**:
  1. URL search params for shareable filters/pagination/tabs.
  2. Server cache (TanStack Query / RSC revalidation) for remote data.
  3. Local `useState`/`useReducer` for ephemeral UI state. Avoid global stores unless state is genuinely cross-cutting.

## 2. Backend & API Design

- **Consistent Resource Contracts**: Use plural nouns (`/api/v1/projects`), semantic HTTP status codes (`200`, `201`, `204`, `400`, `401`, `403`, `404`, `409`, `422`, `429`), and a uniform error envelope:
  ```json
  { "error": { "code": "VALIDATION_ERROR", "message": "...", "details": [] } }
  ```
- **Security Defaults**:
  - Authenticate and authorize on **every** mutation and private read (never rely on UI hiding).
  - Use parameterized queries / ORM builders; never interpolate user input into SQL or HTML.
  - Set `HttpOnly`, `Secure`, `SameSite=Lax` cookies for sessions and enforce CSRF protection on cookie-authenticated mutations.
  - Rate-limit auth, search, and expensive endpoints.
- **Database Migrations**: Keep schema changes additive and reversible; index foreign keys and hot filter columns.

## 3. Performance & Accessibility Checklist

- **Core Web Vitals**: Optimize LCP (`next/image` with explicit dimensions & `priority` above the fold), prevent CLS (reserve layout space for skeletons/media), minimize client JS bundles.
- **Accessibility**: Semantic HTML (`<button>`, `<nav>`, `<main>`), keyboard navigation, visible `:focus-visible` rings, `aria-label` on icon-only controls, WCAG AA contrast (4.5:1).

## 4. Verification Gate

Before finishing any web feature:
1. Run typecheck (`tsc --noEmit`).
2. Run linter (`eslint` / `biome`).
3. Run unit/integration tests (`vitest` / `jest`) for business logic and API handlers.
4. For critical user flows (auth, checkout, forms), verify with a Playwright E2E test or live browser inspection.
