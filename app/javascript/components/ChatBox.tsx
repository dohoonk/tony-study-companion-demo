import React, { useState } from 'react';
import { useMutation } from '@tanstack/react-query';

interface ChatBoxProps {
  studentId: string;
}

export default function ChatBox({ studentId }: ChatBoxProps) {
  const [question, setQuestion] = useState('');
  const [messages, setMessages] = useState<Array<{ question: string; answer: string; confidence: string }>>([]);

  const chatMutation = useMutation({
    mutationFn: async (q: string) => {
      const response = await fetch('/api/companion/chat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ question: q }),
      });
      if (!response.ok) throw new Error('Chat failed');
      return response.json();
    },
    onSuccess: (data, question) => {
      setMessages([...messages, { question, answer: data.answer, confidence: data.confidence }]);
      setQuestion('');
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (question.trim()) {
      chatMutation.mutate(question);
    }
  };

  return (
    <div className="mt-4 flex-shrink-0">
      <div className="h-48 overflow-y-auto border border-gray-200 rounded p-2 mb-2 scrollbar-thin scrollbar-thumb-gray-300 scrollbar-track-gray-100">
        {messages.length === 0 ? (
          <p className="text-gray-500 text-sm">Ask me anything about your lessons!</p>
        ) : (
          messages.map((msg, idx) => (
            <div key={idx} className="mb-2">
              <p className="text-sm font-semibold">You: {msg.question}</p>
              <p className="text-sm text-gray-700">{msg.answer}</p>
              {msg.confidence === 'low' && (
                <p className="text-xs text-orange-600 mt-1">
                  💡 This is a great moment to connect with your tutor.
                </p>
              )}
            </div>
          ))
        )}
      </div>
      <form onSubmit={handleSubmit} className="flex gap-2">
        <input
          type="text"
          value={question}
          onChange={(e) => setQuestion(e.target.value)}
          placeholder="Ask a question..."
          className="flex-1 px-3 py-2 border border-gray-300 rounded text-sm"
          disabled={chatMutation.isPending}
        />
        <button
          type="submit"
          disabled={chatMutation.isPending || !question.trim()}
          className="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600 disabled:opacity-50 text-sm"
        >
          Send
        </button>
      </form>
    </div>
  );
}

