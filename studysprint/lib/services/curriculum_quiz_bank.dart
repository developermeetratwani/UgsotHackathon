import '../models/study_models.dart';

/// Local curriculum-aware Topic Quiz & Practice Question bank (fallback when Groq API is offline/unset).
class CurriculumQuizBank {
  CurriculumQuizBank._();

  static List<QuizQuestion> generate({
    required String subject,
    required String topic,
    required String studentClass,
    required String boardOrExam,
  }) {
    final s = subject.toLowerCase();
    final t = topic.trim().isEmpty ? subject : topic.trim();
    final isCompetitive =
        boardOrExam.contains('JEE') || boardOrExam.contains('NEET') || boardOrExam.contains('Olympiad');

    if (s.contains('math')) {
      return <QuizQuestion>[
        QuizQuestion(
          id: 'q1',
          question:
              '[$studentClass · $boardOrExam] In $t, if a quadratic equation ax² + bx + c = 0 has equal real roots, what is its discriminant (b² - 4ac)?',
          options: const ['Greater than 0', 'Equal to 0', 'Less than 0', 'Always 1'],
          correctIndex: 1,
          explanation: 'Equal real roots occur strictly when the discriminant Δ = b² - 4ac = 0.',
        ),
        QuizQuestion(
          id: 'q2',
          question:
              '[$boardOrExam] For an identity sin²θ + cos²θ in $t, what is its exact value for any real angle θ?',
          options: const ['0', '1', '2', 'Depends on θ'],
          correctIndex: 1,
          explanation: 'By the Pythagorean trigonometric identity, sin²θ + cos²θ = 1 for all real θ.',
        ),
        QuizQuestion(
          id: 'q3',
          question: isCompetitive
              ? '[$boardOrExam Pattern] If α and β are roots of x² - 5x + 6 = 0, find α² + β².'
              : '[$studentClass] If the sum of two roots is 5 and product is 6, which equation has these roots?',
          options: isCompetitive
              ? const ['11', '13', '17', '25']
              : const ['x² + 5x + 6 = 0', 'x² - 5x + 6 = 0', 'x² - 6x + 5 = 0', 'x² + 6x - 5 = 0'],
          correctIndex: 1,
          explanation: isCompetitive
              ? 'α + β = 5 and αβ = 6, so α² + β² = (α + β)² - 2αβ = 25 - 12 = 13.'
              : 'A quadratic with root sum S and product P is x² - Sx + P = 0 → x² - 5x + 6 = 0.',
        ),
        QuizQuestion(
          id: 'q4',
          question: 'When solving word problems in $t, what is the best verification check?',
          options: const [
            'Skip checking units',
            'Substitute the solved root back into the original equation',
            'Assume negative roots are always right',
            'Round every coefficient first',
          ],
          correctIndex: 1,
          explanation: 'Plugging roots back into the original equation catches extraneous or sign errors.',
        ),
      ];
    }

    if (s.contains('science') || s.contains('chem') || s.contains('phys') || s.contains('bio')) {
      return <QuizQuestion>[
        QuizQuestion(
          id: 'q1',
          question:
              '[$studentClass · $boardOrExam] Which law explains why a chemical equation in $t must have equal atoms of each element on both sides?',
          options: const [
            'Law of Definite Proportions',
            'Law of Conservation of Mass',
            'Avogadro Hypothesis',
            'Boyle’s Law',
          ],
          correctIndex: 1,
          explanation: 'Matter is neither created nor destroyed in a chemical reaction (Conservation of Mass).',
        ),
        QuizQuestion(
          id: 'q2',
          question:
              '[$boardOrExam] In $t, an exothermic reaction is identified by which energy change?',
          options: const [
            'Absorbs heat from surroundings',
            'Releases heat energy to surroundings',
            'Stops all molecular motion',
            'Occurs only in vacuum',
          ],
          correctIndex: 1,
          explanation: 'Exothermic reactions release energy (ΔH < 0), warming the surroundings.',
        ),
        QuizQuestion(
          id: 'q3',
          question: isCompetitive
              ? '[$boardOrExam Pattern] If a concave mirror has focal length f = 15 cm, what is its radius of curvature?'
              : '[$studentClass] What is the pH of a neutral aqueous solution at 25°C?',
          options: isCompetitive
              ? const ['7.5 cm', '15 cm', '30 cm', '45 cm']
              : const ['0', '5', '7', '14'],
          correctIndex: isCompetitive ? 2 : 2,
          explanation: isCompetitive
              ? 'Radius of curvature R = 2f = 2 × 15 = 30 cm.'
              : 'Pure neutral water at 25°C has pH = 7 ([H⁺] = 10⁻⁷ M).',
        ),
        QuizQuestion(
          id: 'q4',
          question: 'Which active-recall habit prevents forgetting formulas in $t?',
          options: const [
            'Re-reading silently once',
            'Writing equations and units from memory without notes',
            'Memorizing only chapter titles',
            'Skipping numericals',
          ],
          correctIndex: 1,
          explanation: 'Closed-book formula recall + solving 3 numericals locks procedural memory.',
        ),
      ];
    }

    if (s.contains('computer') || s.contains('cs') || s.contains('coding')) {
      return <QuizQuestion>[
        QuizQuestion(
          id: 'q1',
          question:
              '[$studentClass · $boardOrExam] What is the worst-case time complexity of Binary Search on a sorted array of N elements?',
          options: const ['O(1)', 'O(log N)', 'O(N)', 'O(N log N)'],
          correctIndex: 1,
          explanation: 'Binary search halves the search space each step → O(log N).',
        ),
        QuizQuestion(
          id: 'q2',
          question: 'Which data structure follows LIFO (Last In, First Out) order, essential for recursion in $t?',
          options: const ['Queue', 'Stack', 'Hash Table', 'Graph'],
          correctIndex: 1,
          explanation: 'Function calls and recursion use the call Stack (LIFO).',
        ),
        QuizQuestion(
          id: 'q3',
          question: 'Why must every recursive function in $t define a base case?',
          options: const [
            'To make code longer',
            'To prevent infinite recursion and stack overflow',
            'To disable compiler warnings',
            'To convert loops to strings',
          ],
          correctIndex: 1,
          explanation: 'The base case terminates recursive calls once the smallest subproblem is reached.',
        ),
      ];
    }

    // Generic exam-style recall quiz for English, History, or custom subjects
    return <QuizQuestion>[
      QuizQuestion(
        id: 'q1',
        question:
            '[$studentClass · $boardOrExam] When answering a 5-mark structured question in $subject ($t), what earns full rubric credit?',
        options: const [
          'One vague sentence without terms',
          'Clear thesis/definition, key points with evidence/examples, and conclusion',
          'Only bullet keywords without explanation',
          'Repeating the question prompt twice',
        ],
        correctIndex: 1,
        explanation: 'Examiners award top marks for structured clarity: definition, supported points, and synthesis.',
      ),
      QuizQuestion(
        id: 'q2',
        question: 'In $boardOrExam exam prep for $t, which study method yields the highest retention?',
        options: const [
          'Active recall self-testing + spaced review',
          'Passive highlighting only',
          'Cramming the morning of the exam',
          'Ignoring past mistakes',
        ],
        correctIndex: 0,
        explanation: 'Testing yourself right after finishing a topic doubles retention compared to passive reading.',
      ),
      QuizQuestion(
        id: 'q3',
        question: 'After scoring below 70% on a $t practice check, what is the optimal next step?',
        options: const [
          'Move on immediately',
          'Tag it Formula Weak / Needs Practice and schedule a 1-day spaced review',
          'Delete the session log',
          'Avoid the subject for a week',
        ],
        correctIndex: 1,
        explanation: 'StudySprint’s +1 day spaced repetition targets weak topics before forgetting sets in.',
      ),
    ];
  }
}
