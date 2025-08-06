# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require 'faker'

# Create initial provider status records
providers = %w[ollama huggingface anthropic]
providers.each do |provider|
  ProviderStatus.find_or_create_by(provider: provider, checked_at: 1.hour.ago) do |status|
    status.status = 'active'
    status.response_time = rand(100..500).to_f
  end
end

# Create sample chat sessions
3.times do |i|
  user_id = "demo_user_#{i + 1}"

  chat_session = ChatSession.find_or_create_by(
    user_identifier: user_id,
    name: "Demo Chat Session #{i + 1}"
  )

  # Create sample messages for each session
  [
    { role: 'user', content: 'Hello! Can you help me with a question about Ruby on Rails?' },
    { role: 'assistant', content: 'Absolutely! I\'d be happy to help you with Ruby on Rails. What would you like to know?', provider_used: 'ollama', model_used: 'llama3.1:8b', response_time: 1.2 },
    { role: 'user', content: 'How do I set up background jobs in Rails?' },
    { role: 'assistant', content: 'There are several ways to handle background jobs in Rails. The most popular options include Sidekiq, Resque, and Rails\' built-in Active Job framework...', provider_used: 'ollama', model_used: 'llama3.1:8b', response_time: 2.1 }
  ].each do |msg_data|
    chat_session.messages.find_or_create_by(
      content: msg_data[:content],
      role: msg_data[:role]
    ) do |message|
      message.provider_used = msg_data[:provider_used]
      message.model_used = msg_data[:model_used]
      message.response_time = msg_data[:response_time]
    end
  end
end

# Create sample documents
document_types = %w[text markdown code]
document_types.each_with_index do |doc_type, i|
  Document.find_or_create_by(title: "Sample #{doc_type.capitalize} Document #{i + 1}") do |doc|
    doc.content = case doc_type
    when 'text'
                   Faker::Lorem.paragraphs(number: 3).join("\n\n")
    when 'markdown'
                   "# Sample Markdown\n\nThis is a **sample** markdown document with some _formatting_.\n\n## Code Example\n\n```ruby\ndef hello\n  puts 'Hello, World!'\nend\n```"
    when 'code'
                   "class SampleController < ApplicationController\n  def index\n    @items = Item.all\n    render json: @items\n  end\nend"
    end
    doc.document_type = doc_type
    doc.metadata = { source: 'seed_data', created_by: 'system' }
  end
end

puts "Seeded database with:"
puts "- #{ProviderStatus.count} provider status records"
puts "- #{ChatSession.count} chat sessions"
puts "- #{Message.count} messages"
puts "- #{Document.count} documents"
