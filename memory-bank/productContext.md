# Product Context

## Why This Exists
The AI Study Companion solves critical problems in the tutoring business model:

### Student Problems → Business Impact
| Problem | Result | Business Impact |
|---------|--------|----------------|
| Forgetting concepts between sessions | Loss of confidence | Lower session frequency |
| Not knowing what to practice | Stalling or avoiding work | Less progress → churn |
| Not knowing next steps after goal completion | Assuming they're "done" | **52% drop-off** |
| Hesitating to ask for help | Minor confusion becomes major | Wasted tutor time on reteaching |

## How It Works
1. **During Session**: Tutor session occurs, transcript is stored
2. **After Session**: Transcript is summarized and embedded into vector database
3. **Between Sessions**: Student can:
   - Ask questions (RAG-powered answers with context)
   - Practice adaptively (difficulty adjusts automatically)
   - See progress toward goals
   - Get recommendations for next goals
4. **When Stuck**: System suggests tutor handoff

## User Experience Goals
- **Persistent**: Always available on student dashboard
- **Personal**: Remembers specific struggles and breakthroughs
- **Supportive**: Warm, encouraging tone (like the tutor)
- **Safe**: Knows its limits and asks for human help when needed
- **Proactive**: Nudges for retention and next steps

## Key Workflows
1. **Question Flow**: Ask → RAG retrieval → Contextual answer → Confidence check
2. **Practice Flow**: Start → Problem → Submit → Validate → Adjust difficulty → Repeat
3. **Progress Flow**: Practice → Master skills → Complete goal → See next recommendations
4. **Handoff Flow**: Low confidence → Suggest tutor → Deep link to booking

