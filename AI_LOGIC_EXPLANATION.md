# AI Study Companion - High-Level AI Logic Explanation

## Overview
This document explains how the AI system remembers lessons, assigns adaptive practice, answers questions conversationally, and drives students back to human tutors when needed.

---

## 1. How It Remembers Previous Lessons

### The Memory Pipeline

#### Step 1: Session Ingestion
When a tutoring session ends, a transcript is stored:
```
Tutor: "Hey Maya, how are you feeling about quadratic equations today?"
Student: "I don't get this. I hate this. It's so confusing."
Tutor: "Your frustration makes sense. Let's slow down together..."
```

#### Step 2: Summarization (GPT-4)
The raw transcript is processed by `SessionSummarizerService`:

```ruby
# app/services/session_summarizer_service.rb
```

**What happens:**
- GPT-4 reads the entire transcript
- Extracts structured information:
  - **Topic**: Main subject (e.g., "Quadratic Equations - Discriminant")
  - **Skills Covered**: List of skills worked on
  - **Misconceptions**: Specific struggles (e.g., "Didn't understand why b²-4ac matters")
  - **Context Text**: Narrative summary of the session

**Output Example:**
```json
{
  "topic": "Discriminant Interpretation",
  "skills_covered": ["discriminant_interpretation"],
  "misconceptions": ["Student struggled with understanding why negative discriminant means no real solutions"],
  "context_text": "Maya worked on quadratic equations today. She initially struggled with understanding why b²-4ac matters, but had a breakthrough when she realized that negative discriminant means no real solutions exist. She practiced computing discriminants for several problems and gained confidence."
}
```

#### Step 3: Vector Embedding
The `context_text` is converted to a 1536-dimensional vector:

```ruby
# app/services/openai_embedding_service.rb
embedding = OpenAIEmbeddingService.new.generate_embedding(context_text)
```

**What this does:**
- Converts semantic meaning into numerical representation
- Similar concepts cluster together in vector space
- "negative discriminant" and "no real solutions" will be close in vector space
- "quadratic equations" and "polynomials" will be close

#### Step 4: Storage
The embedding is stored in PostgreSQL with pgvector:

```ruby
# Database structure:
# - companion_memories table: stores the structured summary
# - embeddings table: stores the 1536-dim vector
# - Index: ivfflat index on embeddings for fast similarity search
```

**Why this matters:**
- Fast similarity search (milliseconds even with thousands of memories)
- Semantic matching (finds relevant memories even if wording differs)
- Efficient storage (all in PostgreSQL, no separate vector DB needed)

---

## 2. How It Answers Questions Conversationally

### The RAG (Retrieval Augmented Generation) Flow

#### Step 1: Question Embedding
Student asks: *"What did I work on last?"*

```ruby
# app/services/rag_service.rb
query_embedding = embedding_service.generate_embedding("What did I work on last?")
```

The question is converted to the same 1536-dim vector space.

#### Step 2: Vector Similarity Search
The system searches for the most similar memories:

```ruby
# app/services/rag_service.rb (lines 18-22)
similar_embeddings = Embedding
  .joins(companion_memory: :session)
  .where(sessions: { student_id: student.id })
  .nearest_neighbors(:embedding, query_embedding, distance: "cosine")
  .limit(3)  # Top 3 most relevant
```

**How it works:**
- Calculates cosine similarity between question vector and all memory vectors
- Returns top 3 most similar memories (similarity ≥ 0.72 threshold)
- Filters by student_id (only their own memories)
- Uses ivfflat index for sub-millisecond search

**Example matches:**
- Memory 1: "Maya worked on discriminant interpretation..."
- Memory 2: "Maya struggled with quadratic equations..."
- Memory 3: "Maya practiced factoring trinomials..."

#### Step 3: Context Assembly
The retrieved memories are assembled into context:

```ruby
context = similar_memories.map(&:context_text).join("\n\n")
# Truncate to ≤800 tokens to control costs
```

**Context sent to AI:**
```
Relevant Context:
Maya worked on quadratic equations today. She initially struggled with understanding why b²-4ac matters, but had a breakthrough when she realized that negative discriminant means no real solutions exist...

Maya practiced factoring quadratic trinomials. She remembered the pattern for x²+bx+c and successfully factored x²+7x+12 as (x+3)(x+4)...
```

#### Step 4: Conversational Response (GPT-4o-mini)
The context is injected into the prompt:

```ruby
# app/services/conversational_tutor_service.rb
PROMPT_TEMPLATE = """
You are a warm, supportive learning coach for this specific student.

IMPORTANT: Use the "Relevant Context" provided to answer questions about what the student worked on, their struggles, breakthroughs, and progress.

Be personal and specific - mention what they actually worked on, their breakthroughs, and their struggles.

Return JSON: {"answer": string, "confidence": "high" | "low"}
"""
```

**AI Response:**
```json
{
  "answer": "You worked on quadratic equations recently! Specifically, you focused on understanding the discriminant (b²-4ac). I remember you had a breakthrough when you realized that a negative discriminant means no real solutions exist. You also practiced factoring trinomials and got really good at patterns like x²+7x+12.",
  "confidence": "high"
}
```

**Why this works:**
- The AI has specific context about the student's actual work
- It references real struggles and breakthroughs
- The prompt explicitly instructs using the context (critical for accuracy)
- Confidence is "high" because relevant memories were found

---

## 3. How It Assigns Adaptive Practice

### The Adaptive Algorithm

#### Step 1: Determine Current Difficulty
When starting practice, the system checks recent performance:

```ruby
# app/models/skill.rb (current_difficulty_for)
recent_attempts = last 5 attempts for this skill
current_difficulty = most_common difficulty in recent attempts
```

**Example:**
- Last 5 attempts: [Easy, Easy, Medium, Medium, Medium]
- Current difficulty: **Medium**

#### Step 2: Select Problem
```ruby
# app/services/practice_engine_service.rb (get_next_problem)
available_items = skill.practice_items.where(difficulty: current_difficulty)
# Exclude recently attempted items (within last hour)
# Select random from available items
```

#### Step 3: Answer Validation
When student submits an answer:

```ruby
# app/models/practice_item.rb (validate_answer)
# Priority 1: Pattern matching
if pattern_match?(student_answer)
  return { correct: true }
end

# Priority 2: LLM validator (for open-ended questions)
if needs_validation
  llm_result = validate_with_llm(practice_item, student_answer)
  return llm_result
end
```

**Pattern Matching Examples:**
- Question: "What does a negative discriminant mean?"
- Answer: "No real solutions"
- Pattern: `/no real|no solution|negative/i`
- Result: ✅ Correct (matches pattern)

**LLM Validation (for open-ended):**
- Question: "Create a quadratic with no real solutions"
- Student Answer: "x² + 2x + 5"
- LLM checks: Does b²-4ac < 0? (4 - 20 = -16 < 0) ✅ Correct

#### Step 4: Difficulty Adjustment
After each attempt, accuracy over last 5 attempts is calculated:

```ruby
# app/services/practice_engine_service.rb (determine_next_difficulty)
accuracy = correct_attempts / total_attempts (last 5)

if accuracy >= 75%:
  → Increase difficulty (Easy → Medium → Stretch)
  
if accuracy <= 50%:
  → Decrease difficulty (Stretch → Medium → Easy)
  
if accuracy between 50-75%:
  → Stay at current difficulty
```

**Example Flow:**
1. Student at **Easy** tier
2. Last 5 attempts: [✅, ✅, ✅, ✅, ❌] = 80% accuracy
3. **Decision**: Increase to **Medium**
4. Next problem is Medium difficulty

#### Step 5: Skill Mastery
A skill is mastered when:

```ruby
# app/models/skill.rb (mastered_by?)
# Stretch tier ≥ 60% accuracy twice on different days

attempts_by_day = group attempts by date
days_with_mastery = days where accuracy >= 60%
mastered = days_with_mastery.count >= 2
```

**Example:**
- Monday: 7/10 correct on Stretch = 70% ✅
- Tuesday: 6/10 correct on Stretch = 60% ✅
- **Result**: Skill mastered!

**Why this prevents gaming:**
- Requires consistent performance (not just one lucky day)
- Must perform at Stretch tier (not just Easy)
- Must be on different days (prevents cramming)

---

## 4. How It Drives Students Back to Human Tutors

### Multiple Safety Mechanisms

#### Mechanism 1: Confidence Scoring
The AI returns a confidence level with every answer:

```ruby
# app/services/conversational_tutor_service.rb
response = {
  "answer": "...",
  "confidence": "high" | "low"
}
```

**When confidence is "low":**
- No relevant memories found (similarity < 0.72)
- AI is unsure about the answer
- Question is outside the student's past work

**Frontend can show:**
- "💡 This is a great moment to connect with your tutor."
- Link to book a session

#### Mechanism 2: Circuit Breaker
If OpenAI API is failing:

```ruby
# app/services/circuit_breaker_service.rb
if CircuitBreakerService.safe_mode?
  return {
    answer: "I'm having trouble right now. This is a great moment to connect with your tutor.",
    confidence: "low"
  }
end
```

**How it works:**
- Tracks consecutive API failures
- After 5 failures → circuit opens
- For 5 minutes → all AI calls return tutor handoff message
- After timeout → attempts half-open state

#### Mechanism 3: Practice Difficulty Flags
When student struggles repeatedly:

```ruby
# app/services/practice_engine_service.rb (lines 77-79)
if accuracy <= 50% && student.practice_attempts.for_difficulty("easy").count >= 10
  # Keep at easy but flag for tutor review
  # Frontend can show: "Struggling? Let's connect with your tutor."
end
```

**Example:**
- Student has 12 Easy attempts
- Accuracy: 3/12 = 25% (very low)
- **System**: "You've been working hard on this. It might help to connect with your tutor for some targeted support."

#### Mechanism 4: LLM Validation Failure
When LLM can't validate an answer:

```ruby
# app/services/practice_engine_service.rb (validate_with_llm)
rescue => e
  return {
    correct: nil,  # Flagged as ambiguous
    explanation: "This answer needs review by your tutor."
  }
end
```

**Frontend shows:**
- "Your tutor will review this answer"
- Encourages booking a session

#### Mechanism 5: Error Handling
Any service error defaults to tutor handoff:

```ruby
# app/services/conversational_tutor_service.rb (lines 52-69)
rescue => e
  return {
    answer: "I'm having trouble right now. This is a great moment to connect with your tutor.",
    confidence: "low"
  }
end
```

**Fail-safe approach:**
- If anything breaks → default to tutor handoff
- Never leaves student without help
- Always provides a path forward

---

## Complete Flow Example

### Scenario: Student asks "What did I struggle with?"

1. **Question Embedding**
   - Converts "What did I struggle with?" to vector

2. **Vector Search**
   - Finds memories mentioning "struggle", "difficulty", "confusion"
   - Retrieves: Memory about discriminant confusion

3. **Context Assembly**
   ```
   Relevant Context:
   Maya initially struggled with understanding why b²-4ac matters. 
   She was confused about why negative discriminant means no real solutions...
   ```

4. **AI Response**
   ```json
   {
     "answer": "You struggled with understanding the discriminant at first. Specifically, you weren't sure why b²-4ac matters and what it tells us about solutions. But remember your breakthrough? You realized that negative discriminant means no real solutions exist! That was a big moment.",
     "confidence": "high"
   }
   ```

5. **Frontend Display**
   - Shows personalized answer
   - If confidence is "low", shows tutor booking link

---

## Key Design Principles

### 1. **Always Have a Fallback**
- Every AI call has error handling
- Default to tutor handoff if anything fails
- Never leave student stuck

### 2. **Be Honest About Confidence**
- Return "low" confidence when unsure
- Don't pretend to know something
- Encourage tutor help when appropriate

### 3. **Personalize Through Context**
- Use actual session memories
- Reference specific struggles and breakthroughs
- Make it feel like the AI remembers them

### 4. **Adapt in Real-Time**
- Adjust difficulty based on recent performance
- Don't wait for end-of-session analysis
- React to student's current state

### 5. **Prevent Gaming**
- Skill mastery requires consistency (2 days)
- Must be at Stretch tier (not just Easy)
- Accuracy thresholds prevent lucky streaks

---

## Technical Architecture Summary

```
┌─────────────────────────────────────────────────────────────┐
│                    STUDENT INTERACTION                       │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  1. QUESTION: "What did I work on?"   │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  2. EMBED QUESTION (1536-dim vector)   │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  3. VECTOR SEARCH (pgvector)          │
        │     - Cosine similarity              │
        │     - Top 3 memories (threshold 0.72)│
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  4. ASSEMBLE CONTEXT (≤800 tokens)    │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  5. GPT-4o-mini with Context          │
        │     - Prompt: "Use context to answer"  │
        │     - Returns: answer + confidence    │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  6. RESPONSE WITH CONFIDENCE          │
        │     - High: Show answer              │
        │     - Low: Show answer + tutor link  │
        └───────────────────────────────────────┘
```

---

## Practice Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                 PRACTICE SESSION START                       │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  1. GET CURRENT DIFFICULTY             │
        │     - Check last 5 attempts           │
        │     - Most common difficulty          │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  2. SELECT PROBLEM                    │
        │     - Filter by difficulty            │
        │     - Exclude recent (last hour)      │
        │     - Random selection                │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  3. STUDENT SUBMITS ANSWER            │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  4. VALIDATE ANSWER                   │
        │     Priority 1: Pattern match          │
        │     Priority 2: LLM validator          │
        │     Priority 3: Flag for tutor        │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  5. CALCULATE ACCURACY (last 5)       │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  6. ADJUST DIFFICULTY                 │
        │     ≥75% → Increase                  │
        │     ≤50% → Decrease                  │
        │     Otherwise → Stay                 │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  7. CHECK SKILL MASTERY               │
        │     - Stretch ≥60% twice?            │
        │     - On different days?             │
        │     - If yes → Master skill          │
        └───────────────────────────────────────┘
                            │
                            ▼
        ┌───────────────────────────────────────┐
        │  8. GET NEXT PROBLEM                  │
        │     (Repeat from step 2)             │
        └───────────────────────────────────────┘
```

---

## Summary

The AI system uses a combination of:
- **Vector embeddings** for semantic memory retrieval
- **RAG (Retrieval Augmented Generation)** for context-aware responses
- **Adaptive algorithms** for personalized difficulty
- **Confidence scoring** for safe handoff to human tutors
- **Circuit breakers** for graceful degradation
- **Multiple validation layers** to ensure accuracy

The system is designed to be helpful, personalized, and safe - always knowing when to defer to human expertise.

