# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Development
bin/dev                    # Start all processes (Rails + CSS watcher + JS watcher)

# Setup
./bin/setup                # Install gems, npm packages, prepare database

# Testing
rake test                  # Run full RSpec suite (shows max 5 failures at a time; re-run until all pass)
bundle exec rspec spec/requests/xxx_spec.rb --format documentation  # Single test file

# Linting
npm run lint               # eslint + TypeScript type checking
npm run lint:fix           # Auto-fix lint issues

# Building (production)
npm run build              # lint + build:js
npm run build:css          # Minify CSS with tailwindcss
```

**Do NOT use `rails s` directly** — it skips CSS/JS asset compilation watchers.

Restart is only needed when changing: `config/` files (except `routes.rb`), `Gemfile`, `config/application.yml`, `config/appname.txt`.

For authenticated curl testing: `rails dev:token[test@example.com]` outputs token and example curl command.

Use `rails runner` instead of `rails console` for inserting/checking DB data.

## Architecture

**Rails 7.2 + Stimulus + Hotwire Turbo + Tailwind CSS 3 + PostgreSQL**

This is a skill marketplace platform where users create, distribute, and license AI skills. The app runs as a monolith with server-rendered HTML, Turbo Stream partial updates, and Stimulus for frontend interactivity.

### Domain Model

- **User** — creators who own skills, distributions, and license plans
- **Skill** — AI component created by users (statuses: draft/protected/published; can be encrypted)
- **SkillVersion** — immutable version snapshots of skills
- **Distribution** — a named package grouping multiple skills for release
- **LicensePlan** — defines pricing tiers for skill access
- **License** — a key issued to a buyer; tracked by activation state and expiration
- **ActivatedDevice** — records which devices have activated a given license
- **Administrator** — separate admin-only user accounts for `/admin` dashboard
- **AdminOplog** — audit trail of all admin operations

### Routing Structure

```
/               → home#index (or shared/demo when home/index doesn't exist)
/sign_in|up     → sessions/registrations
/auth/:provider → sessions/omniauth#create (Google, GitHub, Facebook, Twitter)
/skills         → skills CRUD (+ POST :encrypt member action)
/distributions  → distributions CRUD
/licenses       → licenses CRUD
/license_plans  → license_plans CRUD
/admin          → admin namespace (users, administrators, oplogs, GoodJob)
/api/v1         → REST API (licenses/activate, licenses/check_version, sessions, profile)
```

### Frontend Architecture

**Stimulus controllers** handle ALL frontend interactions — no inline JS, no jQuery, no `fetch()`. TypeScript is required (`app/javascript/controllers/`). Never use `turbo-frame` tags or `turbo_stream_from`/`stream_from` in views.

**Turbo Stream pattern**: Controllers render `action.turbo_stream.erb` templates for partial DOM updates. No `respond_to` blocks, no `format.html/json`, no `render json:` (except inside `app/controllers/api/`), no `head :ok`.

**ActionCable channels**: Frontend calls `this.perform('methodName', {params})`. Backend broadcasts `{type: 'event-name', data: {}}`. Frontend auto-routes to `handleEventName(data)`.

### Design System

Colors, gradients, and typography are defined as HSL CSS custom properties in `app/assets/stylesheets/application.css` and reflected in `tailwind.config.js`. **Never use raw Tailwind color classes** (`text-white`, `bg-black`, etc.) — always use semantic tokens.

Existing component classes: `.btn-*`, `.card-*`, `.alert-*`, `.badge-*`, `.form-*`, `.table-*`. Use them instead of creating new ones. Never modify `components.css`.

Icons: Use `<%= lucide_icon "icon-name", class: "w-5 h-5" %>` — never emojis.

### Generators (use these, never manually create)

```bash
rails generate authentication [--navbar-style=STYLE]  # User model + auth system
rails generate stripe_pay [--auth]                    # Payment model + Stripe integration
rails generate llm                                    # LLM service + streaming via ActionCable
rails generate models product name:string:default=Untitled price:decimal:default=0 + category name:string
rails generate model xxx field:type:default=value     # Single model with enhanced syntax
rails generate controller xxx [actions] [--auth] [--single]
rails generate admin_crud xxx                         # Admin CRUD for a model
rails generate channel xxx [actions] [--auth]         # ActionCable channel + Stimulus controller
rails generate stimulus_controller xxx
rails generate service xxx
rails generate pwa
```

`rails g models` uses `+` to separate multiple models and supports `:default=value` and `:serialize` modifiers.

### Architecture Validators

Three RSpec validators run as part of `rake test` and enforce architecture compliance:
- `spec/javascript/stimulus_validation_spec.rb` — Stimulus controller-view integration
- `spec/javascript/turbo_architecture_validation_spec.rb` — Turbo Stream patterns
- `spec/javascript/project_conventions_validation_spec.rb` — Project conventions

All failures are real violations — never dismiss them.

### Files Never to Edit

`application.html.erb`, `admin/base_controller.rb`, `clipboard_controller.ts`, `dropdown_controller.ts`, `theme_controller.ts`

### Background Jobs

GoodJob (no Redis required). Dashboard at `/admin/good_job`. LLM streaming uses `LlmStreamJob.perform_later(channel_name:, prompt:, system:)`.

### i18n

Default locale: `zh-CN`. Supported: `zh-CN`, `en`. Locale files in `config/locales/`.

### Admin Dashboard

Access at `/admin`. Default credentials: `admin` / `admin`. For website management only — no business logic here.

### Environment Variables

Managed via Figaro (`config/application.yml`). See `config/application.yml.example` for required keys: `LLM_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL`, `STRIPE_*`, `SMTP_*`, `OAUTH_CLIENT_*`.
