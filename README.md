# PrescientChat - AI-Powered Rails 8 Showcase

An AI-powered chat application demonstrating the Prescient gem's capabilities with provider fallback mechanisms, built with Rails 8 and modern web technologies.

## Features

- **Multi-Provider AI Chat**: Seamless switching between Ollama (local), HuggingFace, and Anthropic
- **Smart Fallbacks**: Automatic provider failover for reliability
- **Document Embeddings**: Semantic search with pgvector support
- **Content Generation**: Blog posts, code explanations, technical docs
- **Real-time Monitoring**: Provider health tracking and performance metrics
- **Modern Rails 8**: Turbo, Stimulus, SolidCache, SolidQueue

## Quick Start

### Prerequisites
- Ruby 3.3+
- Rails 8.0+
- PostgreSQL 14+
- Node.js 18+

### Setup

#### Option 1: Docker (Recommended)
```bash
# Clone the repository
git clone [repository-url]
cd prescient_sample_app

# Start with PostgreSQL + pgvector
docker-compose up

# Access the application
open http://localhost:3000
```

#### Option 2: Local Development
```bash
# Install dependencies
bundle install

# Setup database with pgvector (required)
bin/rails db:setup

# Start the application
bin/rails server
```

### Environment Configuration
```bash
# Copy environment template
cp .env.example .env

# Edit .env with your API keys
# - HUGGINGFACE_API_KEY=your_key_here  
# - ANTHROPIC_API_KEY=your_key_here
# - Ollama runs locally (no API key needed)
```

## Vector Embeddings (Required)

pgvector is **required** for semantic search functionality:

```bash
# Ubuntu/Docker
sudo apt-get install postgresql-14-pgvector

# macOS  
brew install pgvector
```

**Note**: pgvector is mandatory - the application will not work without it. See [PGVECTOR_SETUP.md](PGVECTOR_SETUP.md) for detailed setup instructions.

## Architecture

- **Models**: Chat sessions, messages, documents, provider status tracking
- **Services**: AI abstraction, provider monitoring, content generation, embeddings
- **Testing**: Minitest with Shoulda matchers, system tests, 100% security scan
- **Quality**: RuboCop styling, Brakeman security analysis

## Docker Commands

```bash
# Development (with live code reloading)
docker-compose up

# Development with Ollama AI service
docker-compose --profile ollama up

# Production build
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up

# Database only (for local Rails development)
docker-compose up db

# View logs
docker-compose logs -f web
```

## Development Commands

```bash
# Run tests
bin/rails test

# Code quality checks  
bundle exec rubocop
bundle exec brakeman

# Generate sample data
bin/rails db:seed

# Provider health check
bin/rails runner "puts ProviderMonitor.system_health_summary"
```

## Project Structure

This is **Phase 1** of the PrescientChat project implementation. See [RAILS_SHOWCASE_PROJECT_PLAN.md](RAILS_SHOWCASE_PROJECT_PLAN.md) for the complete roadmap including:

- Phase 2: Real-time chat interface with Turbo/Stimulus  
- Phase 3: Advanced content generation and semantic search
- Phase 4: Production deployment with Docker

## Technology Stack

- **Backend**: Ruby on Rails 8.0.2
- **Database**: PostgreSQL with optional pgvector extension
- **Caching**: SolidCache (database-backed)
- **Jobs**: SolidQueue (database-backed) 
- **AI**: Prescient gem with multi-provider support
- **Frontend**: Turbo, Stimulus, Importmap (modern Rails defaults)
- **Testing**: Minitest, Capybara, Selenium WebDriver

## Contributing

1. Follow Rails conventions and existing code patterns
2. Run tests and quality checks before committing
3. Update documentation for significant changes
4. Ensure provider fallbacks are working properly

## License

This is a demonstration project showcasing Rails 8 and AI integration patterns.
