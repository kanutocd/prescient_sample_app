-- Initialize pgvector extension for PrescientChat
-- This script runs when the PostgreSQL container starts for the first time

\echo 'Initializing pgvector extension for PrescientChat...'

-- Connect to the main database
\c prescient_sample_app_development;

-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

\echo 'pgvector extension enabled successfully!'

-- Show extension info
SELECT * FROM pg_extension WHERE extname = 'vector';