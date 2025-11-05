import React from 'react';

interface Goal {
  id: number;
  name: string;
  progress_pct: number;
  completed: boolean;
  skills: Array<{ id: number; name: string; mastered: boolean }>;
}

interface ProgressBarsProps {
  goals: Goal[];
}

export default function ProgressBars({ goals }: ProgressBarsProps) {
  if (goals.length === 0) {
    return (
      <div className="mb-4 p-3 bg-gray-50 rounded border border-gray-200">
        <p className="text-xs text-gray-600">No goals yet. Start by setting a learning goal!</p>
      </div>
    );
  }

  return (
    <div className="mb-4">
      <h3 className="text-sm font-semibold mb-3">Multi-Goal Progress</h3>
      <div className="space-y-3 max-h-64 overflow-y-auto pr-2 scrollbar-thin scrollbar-thumb-gray-300 scrollbar-track-gray-100">
        {goals.map((goal) => {
          const isCompleted = goal.completed || goal.progress_pct >= 100;
          const masteredSkills = goal.skills?.filter(s => s.mastered).length || 0;
          const totalSkills = goal.skills?.length || 0;
          
          return (
            <div 
              key={goal.id} 
              className={`p-2 rounded border ${
                isCompleted 
                  ? 'bg-green-50 border-green-200' 
                  : 'bg-gray-50 border-gray-200'
              }`}
            >
              <div className="flex justify-between items-center mb-1">
                <div className="flex items-center gap-2">
                  <span className="text-xs font-medium text-gray-800">{goal.name}</span>
                  {isCompleted && <span className="text-xs">✓</span>}
                </div>
                <span className={`text-xs font-semibold ${
                  isCompleted ? 'text-green-700' : 'text-gray-700'
                }`}>
                  {goal.progress_pct}%
                </span>
              </div>
              <div className="w-full bg-gray-200 rounded-full h-2 mb-1">
                <div
                  className={`h-2 rounded-full transition-all ${
                    isCompleted ? 'bg-green-500' : 'bg-blue-500'
                  }`}
                  style={{ width: `${Math.min(goal.progress_pct, 100)}%` }}
                />
              </div>
              {totalSkills > 0 && (
                <p className="text-xs text-gray-600 mt-1">
                  {masteredSkills}/{totalSkills} skills mastered
                </p>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}

