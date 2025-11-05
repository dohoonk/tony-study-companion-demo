import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import ChatBox from './ChatBox';
import ProgressBars from './ProgressBars';
import NextGoalCard from './NextGoalCard';
import NudgeBanner from './NudgeBanner';
import PracticeModal from './PracticeModal';

interface CompanionPanelProps {
  studentId: string;
}

export default function CompanionPanel({ studentId }: CompanionPanelProps) {
  const [panelOpen, setPanelOpen] = useState(true);
  const [practicing, setPracticing] = useState(false);
  const [activeGoal, setActiveGoal] = useState(null);

  const { data: progress } = useQuery({
    queryKey: ['progress', studentId],
    queryFn: async () => {
      const response = await fetch('/api/companion/progress');
      if (!response.ok) throw new Error('Failed to fetch progress');
      return response.json();
    },
  });

  const activeGoalData = progress?.goals?.find((g) => g.progress_pct < 100);

  return (
    <div className="fixed bottom-4 right-4 w-96 bg-white rounded-lg shadow-lg border border-gray-200 flex flex-col max-h-[85vh]">
      <NudgeBanner studentId={studentId} />
      
      <div className="flex flex-col flex-1 min-h-0">
        <div className="flex-shrink-0 p-4 border-b border-gray-200">
          <div className="flex justify-between items-center">
            <h2 className="text-xl font-bold">Study Companion</h2>
            <button
              onClick={() => setPanelOpen(!panelOpen)}
              className="text-gray-500 hover:text-gray-700"
            >
              {panelOpen ? '−' : '+'}
            </button>
          </div>
        </div>

        {panelOpen && (
          <div className="flex-1 overflow-y-auto p-4">
            <ProgressBars goals={progress?.goals || []} />
            
            {/* Show recommendations for completed goals */}
            {progress?.goals
              ?.filter((g) => g.completed && g.recommended_goals?.length > 0)
              .map((goal) => (
                <NextGoalCard key={goal.id} goal={goal} />
              ))}
            
            {/* Show active goal if no completed goals have recommendations */}
            {activeGoalData && 
             !progress?.goals?.some((g) => g.completed && g.recommended_goals?.length > 0) && (
              <NextGoalCard goal={activeGoalData} />
            )}

            <ChatBox studentId={studentId} />

            <button
              onClick={() => setPracticing(true)}
              className="mt-4 w-full bg-blue-500 text-white px-4 py-2 rounded hover:bg-blue-600"
            >
              Start Practice
            </button>
          </div>
        )}
      </div>

      {practicing && (
        <PracticeModal
          studentId={studentId}
          onClose={() => setPracticing(false)}
        />
      )}
    </div>
  );
}

