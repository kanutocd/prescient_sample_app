class EnablePgvectorExtension < ActiveRecord::Migration[8.0]
  def change
    # Enable pgvector extension - this is a hard requirement for the application
    enable_extension "vector"
  end
end
