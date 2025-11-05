import React, { useState } from 'react';
import { useMutation } from '@tanstack/react-query';

interface PracticeModalProps {
  studentId: string;
  onClose: () => void;
}

export default function PracticeModal({ studentId, onClose }: PracticeModalProps) {
  const [currentProblem, setCurrentProblem] = useState<any>(null);
  const [studentAnswer, setStudentAnswer] = useState('');
  const [result, setResult] = useState<any>(null);
  const [practiceSessionId, setPracticeSessionId] = useState<string | null>(null);

  const startMutation = useMutation({
    mutationFn: async (skillId: number) => {
      const response = await fetch('/api/practice/start', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ skill_id: skillId }),
      });
      if (!response.ok) throw new Error('Failed to start practice');
      return response.json();
    },
    onSuccess: (data) => {
      setCurrentProblem(data.problem);
      setPracticeSessionId(data.practice_session_id);
    },
  });

  const submitMutation = useMutation({
    mutationFn: async ({ itemId, answer }: { itemId: number; answer: string }) => {
      const response = await fetch('/api/practice/submit', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          practice_session_id: practiceSessionId,
          practice_item_id: itemId,
          student_answer: answer,
        }),
      });
      if (!response.ok) throw new Error('Failed to submit answer');
      return response.json();
    },
    onSuccess: (data) => {
      setResult(data);
      if (data.next_problem) {
        setCurrentProblem(data.next_problem);
        setStudentAnswer('');
      }
    },
  });

  const handleStart = () => {
    // For demo, use skill ID 1
    startMutation.mutate(1);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (currentProblem && studentAnswer.trim()) {
      submitMutation.mutate({ itemId: currentProblem.id, answer: studentAnswer });
    }
  };

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
      <div className="bg-white rounded-lg p-6 max-w-2xl w-full mx-4">
        <div className="flex justify-between items-center mb-4">
          <h2 className="text-xl font-bold">Practice Session</h2>
          <button onClick={onClose} className="text-gray-500 hover:text-gray-700">
            ×
          </button>
        </div>

        {!currentProblem ? (
          <div>
            <p className="mb-4">Ready to practice? Let's get started!</p>
            <button
              onClick={handleStart}
              disabled={startMutation.isPending}
              className="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600 disabled:opacity-50"
            >
              {startMutation.isPending ? 'Starting...' : 'Start Practice'}
            </button>
          </div>
        ) : (
          <div>
            <div className="mb-4">
              <h3 className="font-semibold mb-2">Problem:</h3>
              <p className="text-gray-700">{currentProblem.prompt}</p>
            </div>

            {result && (
              <div className={`mb-4 p-3 rounded ${result.correct ? 'bg-green-50' : 'bg-red-50'}`}>
                <p className={result.correct ? 'text-green-800' : 'text-red-800'}>
                  {result.correct ? '✓ Correct!' : '✗ Incorrect'}
                </p>
                <p className="text-sm mt-1">{result.explanation}</p>
              </div>
            )}

            <form onSubmit={handleSubmit}>
              <textarea
                value={studentAnswer}
                onChange={(e) => setStudentAnswer(e.target.value)}
                placeholder="Your answer..."
                className="w-full px-3 py-2 border border-gray-300 rounded mb-2"
                rows={3}
                disabled={submitMutation.isPending}
              />
              <div className="flex gap-2">
                <button
                  type="submit"
                  disabled={submitMutation.isPending || !studentAnswer.trim()}
                  className="px-4 py-2 bg-blue-500 text-white rounded hover:bg-blue-600 disabled:opacity-50"
                >
                  {submitMutation.isPending ? 'Submitting...' : 'Submit'}
                </button>
                <button
                  type="button"
                  onClick={onClose}
                  className="px-4 py-2 bg-gray-200 text-gray-700 rounded hover:bg-gray-300"
                >
                  Close
                </button>
              </div>
            </form>
          </div>
        )}
      </div>
    </div>
  );
}

