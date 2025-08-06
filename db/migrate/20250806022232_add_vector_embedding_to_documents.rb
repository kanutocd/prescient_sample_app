class AddVectorEmbeddingToDocuments < ActiveRecord::Migration[8.0]
  def change
    # Remove the old text-based embedding column
    remove_column :documents, :embedding, :text
    
    # Add the new vector embedding column (1536 dimensions for most embedding models)
    # Common embedding dimensions: 384 (MiniLM), 768 (BERT), 1536 (OpenAI), 4096 (larger models)
    add_column :documents, :embedding, :vector, limit: 1536
    
    # Add index for efficient similarity search using cosine distance
    add_index :documents, :embedding, using: :ivfflat, opclass: :vector_cosine_ops
  end
end