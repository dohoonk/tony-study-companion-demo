class Api::SessionsController < Api::BaseController
  # For external API ingestion (uses API key auth)
  skip_before_action :authenticate_user!, only: [:create]
  before_action :authenticate_api_key!, only: [:create]

  def create
    # Create session from external payload
    student = Student.find_by!(user_id: User.find_by!(email: params[:student_external_id]))
    
    session = Session.create!(
      student: student,
      subject: params[:subject],
      duration_minutes: params[:duration_minutes],
      transcript: params[:transcript],
      occurred_at: params[:occurred_at] || Time.current,
      status: :completed
    )

    render json: { id: session.id, status: "created" }, status: :created
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Student not found" }, status: :not_found
  rescue => e
    Rails.logger.error("Session creation error: #{e.message}")
    render json: { error: "Unable to create session" }, status: :internal_server_error
  end

  def summarize
    session = Session.find(params[:id])
    
    if session.summarized?
      render json: { status: "already_summarized", companion_memory_id: session.companion_memory.id }
      return
    end

    summarizer = SessionSummarizerService.new
    embedding_service = OpenAIEmbeddingService.new

    # Summarize transcript
    summary = summarizer.summarize(session.transcript)

    # Create companion memory
    memory = CompanionMemory.create!(
      session: session,
      topic: summary[:topic],
      skills_covered: summary[:skills_covered],
      misconceptions: summary[:misconceptions],
      context_text: summary[:context_text]
    )

    # Generate and store embedding
    embedding_vector = embedding_service.generate_embedding(summary[:context_text])
    Embedding.create!(
      companion_memory: memory,
      embedding: embedding_vector
    )

    # Update session status
    session.update(status: :summarized)

    render json: { 
      status: "summarized", 
      companion_memory_id: memory.id 
    }
  rescue => e
    Rails.logger.error("Summarization error: #{e.message}")
    render json: { error: "Unable to summarize session" }, status: :internal_server_error
  end

  private

  def authenticate_api_key!
    api_key = request.headers["X-API-Key"] || params[:api_key]
    expected_key = ENV["EXTERNAL_API_KEY"]

    unless expected_key && api_key == expected_key
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end

