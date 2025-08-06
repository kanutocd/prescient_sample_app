# Verify pgvector extension is available on application startup
Rails.application.config.after_initialize do
  begin
    # Check if pgvector extension is installed and enabled
    result = ActiveRecord::Base.connection.execute(
      "SELECT 1 FROM pg_available_extensions WHERE name = 'vector' AND installed_version IS NOT NULL"
    )
    
    if result.count == 0
      Rails.logger.fatal "❌ pgvector extension is not installed or enabled!"
      Rails.logger.fatal "   PrescientChat requires pgvector for embedding functionality."
      Rails.logger.fatal "   Please install pgvector and enable it with: CREATE EXTENSION vector;"
      Rails.logger.fatal "   See PGVECTOR_SETUP.md for detailed installation instructions."
      
      if Rails.env.development? || Rails.env.test?
        puts "\n" + "="*70
        puts "❌ PGVECTOR EXTENSION NOT FOUND"
        puts "="*70
        puts "PrescientChat requires the pgvector PostgreSQL extension."
        puts ""
        puts "Install pgvector:"
        puts "• Ubuntu/Docker: sudo apt-get install postgresql-14-pgvector"
        puts "• macOS: brew install pgvector"
        puts ""
        puts "Then enable the extension in your database:"
        puts "• psql -d your_database -c 'CREATE EXTENSION vector;'"
        puts ""
        puts "See PGVECTOR_SETUP.md for detailed instructions."
        puts "="*70
        puts ""
        
        exit 1
      end
    else
      Rails.logger.info "✅ pgvector extension is available and enabled"
    end
    
  rescue ActiveRecord::StatementInvalid => e
    Rails.logger.error "Failed to check pgvector availability: #{e.message}"
    # Don't fail in production if we can't check - database might not be ready yet
    unless Rails.env.production?
      puts "❌ Could not verify pgvector extension (database connection issue)"
      exit 1
    end
  end
end