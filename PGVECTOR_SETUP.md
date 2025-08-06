# pgvector Setup Guide

This document explains how to set up pgvector for the PrescientChat application.

## What is pgvector?

pgvector is a PostgreSQL extension that provides efficient vector storage and similarity search capabilities. It's **required** for the PrescientChat application to work with embeddings.

## Requirements

**pgvector is mandatory** - the application will not work without it. The application uses pgvector for:

- **Efficient storage**: Optimized vector data types
- **Fast similarity search**: Hardware-accelerated vector operations
- **Scalability**: Handles millions of vectors efficiently
- **Advanced indexing**: IVFFlat and HNSW indexes for sub-linear search

## Installation

### Ubuntu/Docker
```bash
# Install pgvector extension
sudo apt-get update
sudo apt-get install postgresql-14-pgvector

# Or for PostgreSQL 15+
sudo apt-get install postgresql-15-pgvector
```

### macOS (Homebrew)
```bash
# Install pgvector
brew install pgvector

# Restart PostgreSQL
brew services restart postgresql
```

### Docker Compose (Recommended for Development)

Update your `docker-compose.yml` to use a PostgreSQL image with pgvector:

```yaml
version: '3.8'
services:
  db:
    image: ankane/pgvector:latest  # PostgreSQL with pgvector pre-installed
    environment:
      POSTGRES_DB: prescient_sample_app_development
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

## Enabling pgvector in the Application

Once pgvector is installed on your PostgreSQL server:

1. **Generate and run the pgvector migrations**:
   ```bash
   bin/rails generate migration EnablePgvectorExtension
   bin/rails generate migration AddVectorEmbeddingToDocuments
   bin/rails db:migrate
   ```

2. **The application will automatically detect pgvector availability** and switch to vector-based storage.

## Migration Scripts

If you need to create the migrations manually, here are the commands:

### Enable pgvector Extension
```ruby
# db/migrate/xxx_enable_pgvector_extension.rb
class EnablePgvectorExtension < ActiveRecord::Migration[8.0]
  def change
    enable_extension "vector"
  end
end
```

### Add Vector Column to Documents
```ruby
# db/migrate/xxx_add_vector_embedding_to_documents.rb
class AddVectorEmbeddingToDocuments < ActiveRecord::Migration[8.0]
  def change
    # Remove old text-based embedding column
    remove_column :documents, :embedding, :text
    
    # Add vector embedding column (1536 dimensions for most models)
    add_column :documents, :embedding, :vector, limit: 1536
    
    # Add efficient similarity search index
    add_index :documents, :embedding, using: :ivfflat, opclass: :vector_cosine_ops
  end
end
```

## Why pgvector is Required

PrescientChat is designed as a production-grade AI application that requires:

- **Efficient Vector Storage**: Native PostgreSQL vector types for optimal performance
- **Scalable Similarity Search**: Hardware-accelerated vector operations
- **Production Performance**: Sub-second search across millions of documents
- **Database Consistency**: ACID compliance for vector data

## Verification

To verify pgvector is working:

```ruby
# In Rails console
# Check if pgvector extension is enabled
ActiveRecord::Base.connection.execute(
  "SELECT 1 FROM pg_available_extensions WHERE name = 'vector' AND installed_version IS NOT NULL"
).any?
# => true (if pgvector is installed and enabled)

# Create a document with embedding
doc = Document.create!(
  title: "Test Document",
  content: "This is a test document for pgvector",
  document_type: "text"
)

# Generate embedding
EmbeddingService.new.generate_embedding_for_document(doc)

# Check embedding storage
doc.reload
doc.embedding.class
# => Pgvector::Vector
```

## Troubleshooting

### "Extension vector does not exist"
- pgvector is not installed on your PostgreSQL server
- Install pgvector extension using the instructions above

### "Could not open extension control file"
- pgvector extension files are not in the correct location
- Reinstall pgvector or check your PostgreSQL version compatibility

### Performance Issues
- Make sure you have the proper indexes created
- Consider adjusting the IVFFlat parameters for your dataset size
- Monitor query plans with `EXPLAIN ANALYZE`

## Next Steps

Once pgvector is set up:

1. **Regenerate all embeddings**: `EmbeddingService.regenerate_all_embeddings`
2. **Monitor performance**: Use `EXPLAIN ANALYZE` on similarity queries  
3. **Tune indexes**: Adjust IVFFlat lists parameter based on dataset size
4. **Consider HNSW**: For very large datasets, consider HNSW indexes

## Configuration

The application automatically detects pgvector availability. No configuration changes are needed - it will use the best available method for vector storage and search.