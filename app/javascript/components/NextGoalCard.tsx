import React from 'react';

interface RecommendedGoal {
  id: number;
  name: string;
  priority: number;
}

interface Goal {
  id: number;
  name: string;
  progress_pct: number;
  completed: boolean;
  recommended_goals?: RecommendedGoal[];
}

interface NextGoalCardProps {
  goal: Goal;
}

export default function NextGoalCard({ goal }: NextGoalCardProps) {
  if (!goal.completed || !goal.recommended_goals || goal.recommended_goals.length === 0) {
    return null;
  }

  // Sort by priority (lower number = higher priority)
  const sortedRecommendations = [...goal.recommended_goals].sort((a, b) => a.priority - b.priority);

  return (
    <div className="mt-4 p-4 bg-gradient-to-r from-green-50 to-blue-50 border border-green-200 rounded-lg shadow-sm">
      <div className="flex items-center gap-2 mb-3">
        <span className="text-2xl">🎉</span>
        <div>
          <p className="text-sm font-semibold text-green-800">Goal Complete!</p>
          <p className="text-xs text-green-700">Amazing work on "{goal.name}"!</p>
        </div>
      </div>
      
      <div className="mt-3">
        <p className="text-xs font-semibold text-gray-700 mb-2">Recommended Next Steps:</p>
        <ul className="space-y-2">
          {sortedRecommendations.map((recGoal) => (
            <li key={recGoal.id} className="flex items-center gap-2">
              <span className="text-blue-600 font-semibold">→</span>
              <span className="text-sm text-gray-800">{recGoal.name}</span>
            </li>
          ))}
        </ul>
      </div>
      
      <button className="mt-3 w-full text-xs bg-blue-500 text-white px-3 py-1.5 rounded hover:bg-blue-600 transition-colors">
        Start Next Goal
      </button>
    </div>
  );
}

