import 'package:flutter/material.dart';
import '../theme.dart';

// Everything here is bundled inside the app, so AccelLab works fully offline.

enum Motion { intro, positive, negative, zero, formula }

class Lesson {
  final int id;
  final int difficulty;
  final String title;
  final String short;
  final String body;
  final String? remember;
  final String? formula;
  final String? example;
  final Motion motion;
  final Color color;
  const Lesson({
    required this.id,
    required this.difficulty,
    required this.title,
    required this.short,
    required this.body,
    required this.motion,
    required this.color,
    this.remember,
    this.formula,
    this.example,
  });

  String titleFor(bool tagalog) =>
      tagalog ? (_lessonTitlesTl[id] ?? title) : title;
  String shortFor(bool tagalog) =>
      tagalog ? (_lessonShortsTl[id] ?? short) : short;
  String bodyFor(bool tagalog) =>
      tagalog ? (_lessonBodiesTl[id] ?? body) : body;
  String? rememberFor(bool tagalog) =>
      tagalog ? (_lessonRemindersTl[id] ?? remember) : remember;
  String? exampleFor(bool tagalog) =>
      tagalog ? (_lessonExamplesTl[id] ?? example) : example;
}

const List<Lesson> lessons = [
  Lesson(
    id: 1,
    difficulty: 1,
    title: 'Introduction to Acceleration',
    short: 'Understand how velocity changes over time.',
    body: 'Acceleration describes how quickly velocity changes over time. '
        'An object accelerates when it speeds up, slows down, or changes direction. '
        'Velocity includes both speed and direction, so a turning vehicle can accelerate even when its speed stays the same.',
    remember: 'A change in velocity means acceleration.',
    formula: 'a = (vf − vi) / t',
    example: 'A bao-bao changes from 0 m/s to 12 m/s in 6 s.\n'
        'a = (12 − 0) / 6 = 2 m/s²',
    motion: Motion.intro,
    color: C.sky,
  ),
  Lesson(
    id: 2,
    difficulty: 1,
    title: 'Speed vs. Velocity',
    short: 'Compare speed, velocity, and changes in direction.',
    body:
        'Speed tells how fast an object moves. Velocity tells how fast and in what direction. '
        'A bicycle traveling around a bend changes velocity because its direction changes, even if its speed stays constant. '
        'Acceleration is the change in velocity over time.',
    remember: 'Velocity includes direction; speed does not.',
    motion: Motion.positive,
    color: C.teal,
  ),
  Lesson(
    id: 3,
    difficulty: 2,
    title: 'Net Force Causes Acceleration',
    short: 'Relate net force, mass, and acceleration with Newton’s Second Law.',
    body:
        'A net force changes an object’s velocity. Newton’s Second Law states that acceleration equals net force divided by mass. A larger net force creates more acceleration for the same mass; a larger mass needs more force for the same acceleration. Acceleration points in the direction of the net force.',
    remember: 'Fnet = ma; acceleration points in the direction of net force.',
    formula: 'a = Fnet / m',
    example: 'A 2 kg cart experiences a net force of 6 N.\na = 6 / 2 = 3 m/s²',
    motion: Motion.formula,
    color: C.orange,
  ),
  Lesson(
    id: 4,
    difficulty: 2,
    title: 'Acceleration Formula',
    short: 'Calculate acceleration from initial and final velocity and time.',
    body:
        'Subtract the initial velocity from the final velocity, then divide by elapsed time. Keep velocity signs consistent when direction matters. Acceleration is measured in meters per second squared (m/s²).',
    remember: 'Identify vi, vf, and t before substituting.',
    formula: 'a = (vf − vi) / t',
    example:
        'A car changes from 4 m/s to 16 m/s in 4 s.\na = (16 − 4) / 4 = 3 m/s²',
    motion: Motion.formula,
    color: C.purple,
  ),
  Lesson(
    id: 5,
    difficulty: 3,
    title: 'Positive and Negative Acceleration',
    short: 'Interpret acceleration signs using both velocity and direction.',
    body:
        'The sign of acceleration shows its direction relative to the chosen positive direction. It does not alone tell whether an object speeds up or slows down. Velocity and acceleration in the same direction increase speed; opposite directions decrease speed.',
    remember:
        'Same direction: speed increases. Opposite directions: speed decreases.',
    formula: 'Same signs → speeding up\nOpposite signs → slowing down',
    example:
        'Moving right at +20 m/s with a = −2 m/s² means the object is slowing down. Moving left at −10 m/s with a = −2 m/s² means it is speeding up to the left.',
    motion: Motion.negative,
    color: C.blue,
  ),
  Lesson(
    id: 6,
    difficulty: 3,
    title: 'Acceleration Graphs',
    short: 'Read acceleration from the slope of a velocity–time graph.',
    body:
        'In a velocity–time graph, time is on the horizontal axis and velocity is on the vertical axis. The slope gives acceleration. An upward line has positive acceleration, a flat line has zero acceleration, and a downward line has negative acceleration.',
    remember: 'Slope = change in velocity / change in time.',
    formula: 'a = Δv / Δt',
    example:
        'Velocity rises from 4 m/s at 2 s to 16 m/s at 6 s.\na = (16 − 4) / (6 − 2) = 3 m/s²',
    motion: Motion.formula,
    color: C.teal,
  ),
  Lesson(
    id: 7,
    difficulty: 4,
    title: 'Real-Life Acceleration',
    short: 'Identify velocity changes in familiar vehicles and situations.',
    body:
        'Cars, buses, bicycles, airplanes, and balls accelerate whenever their velocity changes. This includes speeding up, slowing down, and turning. Compare the direction and speed before and after each situation to decide how velocity changed.',
    remember: 'Turning is acceleration even when speed stays constant.',
    example:
        'A bus traveling around a curve at steady speed changes direction, so its velocity changes and it is accelerating.',
    motion: Motion.intro,
    color: C.orange,
  ),
  Lesson(
    id: 8,
    difficulty: 4,
    title: 'Acceleration Mastery',
    short:
        'Combine formulas, signs, units, and graphs to solve motion problems.',
    body:
        'Use the acceleration formula, interpret its sign with direction, and read the slope of velocity–time graphs. For each problem, list known values, choose a relationship, calculate carefully, and check whether the result and unit make sense.',
    remember:
        'a = (vf − vi) / t, measured in m/s²; on a velocity–time graph, a is the slope.',
    formula: 'a = (vf − vi) / t',
    example:
        'A vehicle changes from 5 m/s to 17 m/s in 4 s.\na = (17 − 5) / 4 = 3 m/s²',
    motion: Motion.formula,
    color: C.purple,
  ),
];

const Map<int, String> _lessonTitlesTl = {
  1: 'Panimula sa Akselerasyon',
  2: 'Speed at Velocity',
  3: 'Netong Puwersa ang Sanhi ng Akselerasyon',
  4: 'Pormula ng Akselerasyon',
  5: 'Positibo at Negatibong Akselerasyon',
  6: 'Mga Grap ng Akselerasyon',
  7: 'Akselerasyon sa Tunay na Buhay',
  8: 'Pagkadalubhasa sa Akselerasyon',
};

const Map<int, String> _lessonShortsTl = {
  1: 'Unawain kung paano nagbabago ang velocity sa paglipas ng oras.',
  2: 'Ihambing ang speed, velocity, at pagbabago ng direksiyon.',
  3: 'Pag-ugnayin ang netong puwersa, masa, at akselerasyon.',
  4: 'Kalkulahin ang akselerasyon mula sa velocity at oras.',
  5: 'Unawain ang tanda gamit ang velocity at direksiyon.',
  6: 'Kunin ang akselerasyon mula sa slope ng grap.',
  7: 'Kilalanin ang pagbabago ng velocity sa pang-araw-araw na sitwasyon.',
  8: 'Pagsamahin ang pormula, tanda, yunit, at grap.',
};

const Map<int, String> _lessonBodiesTl = {
  1: 'Ipinapakita ng akselerasyon kung gaano kabilis nagbabago ang bilis.\n\n'
      'Bumibilis ang kotse kapag nagbabago ang takbo nito mula 0 m/s papuntang 5 m/s at saka 10 m/s. Nagbabago ang bilis nito bawat segundo.',
  2: 'May positibong akselerasyon kapag bumibilis ang isang bagay.\n\n'
      'Pansinin ang mga tuldok: palayo nang palayo ang pagitan ng mga ito habang bumibilis ang kotse.',
  3: 'May negatibong akselerasyon kapag bumabagal ang isang bagay.\n\n'
      'Halimbawa nito ang pagpreno. Nagdidikit ang mga tuldok habang bumabagal ang kotse.',
  4: 'Serong akselerasyon kapag hindi nagbabago ang bilis.\n\n'
      'Pare-pareho ang distansiyang nalalakbay bawat segundo ng kotse na bumibiyahe sa tuloy-tuloy na bilis, kaya magkakapantay ang pagitan ng mga tuldok.',
  5: 'Gamitin ang pormulang ito upang kalkulahin ang akselerasyon:',
  6: 'Pumili muna ng direksiyong ituturing na positibo. Kung gumagalaw pakanan ang kariton at bumibilis ito, positibo ang akselerasyon. Kung pakanan ito ngunit bumabagal, pakaliwa ang akselerasyon kaya negatibo ang tanda.\n\n'
      'Maaari ring positibo ang akselerasyon ng bagay na gumagalaw pakaliwa kung bumabagal ito. Ipinapakita ng tanda ang direksiyon; nakadepende naman sa pagtutugma ng bilis at akselerasyon kung bumibilis o bumabagal ang bagay.',
  7: 'Ipinapakita ng grap ng bilis at oras kung paano nagbabago ang bilis sa paglipas ng oras. Ang slope nito ang akselerasyon: pagbabago ng bilis na hinati sa pagbabago ng oras.\n\n'
      'Ang linyang pataas ay nangangahulugang positibong akselerasyon; pababang linya ay negatibo; at pahalang na linya ay sero.',
  8: 'Kapag pare-pareho ang akselerasyon, ang huling bilis ay katumbas ng panimulang bilis dagdag ang akselerasyon na minultiplika sa lumipas na oras. Gamitin nang tama ang positibo at negatibong tanda upang maisama ang direksiyon.',
  9: 'Kapag pare-pareho ang akselerasyon, makukuha ang displacement mula sa panimulang bilis, oras, at akselerasyon. Gumagana ito kahit bumabagal ang bagay basta pare-pareho ang paggamit ng mga tanda.',
  10: 'Pumili ng dalawang punto sa grap ng bilis at oras at kalkulahin ang taas na hinati sa haba. Sa kurbadong grap, katamtamang akselerasyon ang makukuha sa pagitan ng dalawang punto; ang slope sa isang sandali naman ang agarang akselerasyon.',
  11: 'May ilang problema sa galaw na binubuo ng maraming yugto. Kalkulahin ang bilis sa dulo ng bawat yugto at gamitin iyon bilang panimulang bilis ng susunod. Itala nang magkahiwalay ang oras at tanda ng bawat yugto.',
  12: 'May distansiyang nalalakbay ang drayber habang nagrereaksiyon bago gumana ang preno, at may dagdag na distansiya habang bumabagal ang sasakyan. Ang kabuuang distansiya ng paghinto ay distansiya sa reaksiyon dagdag ang distansiya sa pagpreno. Panatilihing magkakapareho ang unit at tandaan na salungat sa direksiyon ng galaw ang akselerasyon sa pagpreno.',
  13: 'May ilang magkaugnay na pormula para sa galaw na may pare-parehong akselerasyon. Ilista ang mga alam na halaga, tukuyin ang hinahanap, at piliin ang pormulang naglalaman ng mga iyon nang walang dagdag na hindi kailangang unknown. Suriin ang mga unit at kung makatuwiran ang direksiyon ng sagot.',
};

const Map<int, String> _lessonRemindersTl = {
  1: 'May akselerasyon kapag nagbabago ang velocity.',
  2: 'May direksiyon ang velocity; wala nito ang speed.',
  3: 'Fnet = ma; nasa direksiyon ng netong puwersa ang akselerasyon.',
  4: 'Tukuyin muna ang vi, vf, at t bago ipalit sa pormula.',
  5: 'Magkaparehong direksiyon: bumibilis. Magkasalungat: bumabagal.',
  6: 'Slope = pagbabago sa velocity / pagbabago sa oras.',
  7: 'Ang pagliko ay akselerasyon kahit pareho ang speed.',
  8: 'a = (vf − vi) / t; sa grap ng velocity–time, slope ang a.',
};

const Map<int, String> _lessonExamplesTl = {
  1: 'Nagbago ang bilis ng bao-bao mula 0 m/s hanggang 12 m/s sa loob ng 6 s.\na = (12 − 0) / 6 = 2 m/s²',
  3: 'Ang 2 kg na kariton ay tinulak ng netong puwersang 6 N.\na = 6 / 2 = 3 m/s²',
  4: 'Nagbago ang bilis ng kotse mula 4 m/s hanggang 16 m/s sa loob ng 4 s.\na = (16 − 4) / 4 = 3 m/s²',
  5: 'Gumagalaw pakanan sa +20 m/s ang bagay at may a = −2 m/s²; bumabagal ito. Kung pakanan naman ang acceleration habang gumagalaw pakaliwa, bumabagal din ito.',
  6: 'Tumaas ang velocity mula 4 m/s sa 2 s hanggang 16 m/s sa 6 s.\na = (16 − 4) / (6 − 2) = 3 m/s²',
  7: 'Umiikot sa kurba ang bus sa parehong speed. Nagbabago ang direksiyon ng velocity kaya may akselerasyon ito.',
  8: 'Nagbago ang velocity ng sasakyan mula 5 m/s hanggang 17 m/s sa loob ng 4 s.\na = (17 − 5) / 4 = 3 m/s²',
};

class Example {
  final String name;
  final IconData icon;
  final String story;
  final String question;
  final bool answer;
  final String why;
  const Example(
      this.name, this.icon, this.story, this.question, this.answer, this.why);
}

const List<Example> examples = [
  Example(
    'Car',
    Icons.directions_car,
    'A car waits at a red light. When the light turns green, it starts moving and reaches 20 m/s.',
    'Is the car accelerating?',
    true,
    'Its velocity is changing (getting faster).',
  ),
  Example(
    'Bicycle',
    Icons.pedal_bike,
    'A bicycle accelerates when it changes from a slow speed to a faster speed.',
    'Is the bicycle accelerating?',
    true,
    'The bicycle is accelerating because its velocity is changing (getting faster).',
  ),
  Example(
    'Bus',
    Icons.directions_bus,
    'A bus travels along a straight road at a steady 15 m/s.',
    'Is the bus accelerating?',
    false,
    'Its velocity is not changing, so the acceleration is zero.',
  ),
  Example(
    'Elevator',
    Icons.elevator,
    'An elevator slows down smoothly as it arrives at the top floor.',
    'Is the elevator accelerating?',
    true,
    'Slowing down is a change in velocity, so it has negative acceleration.',
  ),
  Example(
    'Ball',
    Icons.sports_soccer,
    'A ball is thrown straight up and slows down as it rises.',
    'Is the ball accelerating?',
    true,
    'Its velocity keeps changing (getting slower), so it has negative acceleration.',
  ),
  Example(
    'Airplane',
    Icons.flight,
    'An airplane cruises at a constant speed in a straight line.',
    'Is the airplane accelerating?',
    false,
    'A constant velocity means zero acceleration.',
  ),
];

class Quiz {
  final String q;
  final List<String> options;
  final int answer;
  final String why;
  final int lessonId;
  const Quiz(this.q, this.options, this.answer, this.why, this.lessonId);
  String questionFor(bool tagalog) => tagalog ? (_quizQuestionsTl[q] ?? q) : q;
  List<String> optionsFor(bool tagalog) => tagalog
      ? options.map((option) => _quizWordsTl[option] ?? option).toList()
      : options;
  String whyFor(bool tagalog) =>
      tagalog ? (_quizExplanationsTl[why] ?? why) : why;
}

const List<Quiz> quiz = [
  Quiz(
    'A motorcycle changes from 5 m/s to 15 m/s in 5 seconds. What is its acceleration?',
    ['1 m/s²', '2 m/s²', '3 m/s²', '5 m/s²'],
    1,
    'a = (15 − 5) / 5 = 2 m/s²',
    5,
  ),
  Quiz(
    'A car speeds up from 0 m/s to 20 m/s in 4 seconds. What is its acceleration?',
    ['20 m/s²', '80 m/s²', '5 m/s²', '4 m/s²'],
    2,
    'a = (20 − 0) / 4 = 5 m/s²',
    5,
  ),
  Quiz(
    'A train slows from 30 m/s to 10 m/s in 10 seconds. What is its acceleration?',
    ['−2 m/s²', '2 m/s²', '−3 m/s²', '−20 m/s²'],
    0,
    'a = (10 − 30) / 10 = −2 m/s². The negative sign means it is slowing down.',
    3,
  ),
  Quiz(
    'An object moves with constant velocity. Its acceleration is…',
    ['Zero', 'Positive', 'Negative', 'Infinite'],
    0,
    'Constant velocity means no change in velocity, so acceleration is zero.',
    4,
  ),
  Quiz(
    'Which situation describes negative acceleration?',
    [
      'An object speeding up',
      'An object slowing down',
      'An object at constant speed',
      'An object at rest'
    ],
    1,
    'Slowing down means velocity decreases, which is negative acceleration.',
    3,
  ),
  Quiz(
    'Which is the unit of acceleration?',
    ['m', 'm/s', 's²', 'm/s²'],
    3,
    'Acceleration is change in velocity (m/s) per second, so m/s².',
    5,
  ),
  Quiz(
    'A cyclist speeds up from 2 m/s to 8 m/s in 3 seconds. What is the acceleration?',
    ['1 m/s²', '3 m/s²', '2 m/s²', '6 m/s²'],
    2,
    'a = (8 − 2) / 3 = 2 m/s²',
    2,
  ),
  Quiz(
    'A runner speeds up from 0 to 6 m/s in 2 seconds. What is the acceleration?',
    ['3 m/s²', '12 m/s²', '6 m/s²', '0.33 m/s²'],
    0,
    'a = (6 − 0) / 2 = 3 m/s²',
    2,
  ),
  Quiz(
    'Starting from rest, an object accelerates at 3 m/s² for 4 seconds. What is its final velocity?',
    ['7 m/s', '12 m/s', '1.3 m/s', '24 m/s'],
    1,
    'vf = vi + a × t = 0 + 3 × 4 = 12 m/s',
    5,
  ),
  Quiz(
    'Acceleration tells us how quickly ___ changes.',
    ['Position', 'Velocity', 'Mass', 'Distance'],
    1,
    'Acceleration is the rate of change of velocity.',
    1,
  ),
];

// Session assessments follow the question focus in the supplied session plans.
const Map<int, List<Quiz>> sessionQuizzes = {
  1: [
    Quiz(
        'What does acceleration describe?',
        [
          'The distance traveled by an object',
          'The rate of change of velocity over time',
          'The total time an object moves',
          'The position of an object on a road'
        ],
        1,
        'Acceleration is the rate of change of velocity over time.',
        1),
    Quiz(
        'Which situation shows a bao-bao accelerating?',
        [
          'A bao-bao remains parked beside the road.',
          'A bao-bao travels straight at a steady velocity.',
          'A bao-bao slows down as it approaches a stop.',
          'A bao-bao remains in the same position.'
        ],
        2,
        'Slowing down changes velocity, so the bao-bao is accelerating.',
        1),
    Quiz(
        'A bao-bao increases its velocity from 5 m/s to 10 m/s. What happens to its motion?',
        [
          'It speeds up.',
          'It slows down.',
          'It remains at rest.',
          'It maintains a constant velocity.'
        ],
        0,
        'Velocity increases from 5 m/s to 10 m/s, so the bao-bao speeds up.',
        1),
    Quiz(
        'A bao-bao moves at 20 m/s and turns right while maintaining the same speed. Is it accelerating?',
        [
          'No, because its speed remains the same.',
          'No, because it is still moving.',
          'Yes, because its direction changes.',
          'Yes, because its speed becomes zero.'
        ],
        2,
        'A change in direction is a change in velocity, so the bao-bao is accelerating even at constant speed.',
        1),
    Quiz(
        'Which statement best explains why slowing down is also acceleration?',
        [
          'Acceleration happens only when an object moves faster.',
          "Slowing down changes an object's velocity over time.",
          'An object must stop before it accelerates.',
          'Acceleration happens only when an object changes its position.'
        ],
        1,
        'Slowing down changes velocity over time, so it is acceleration.',
        1),
  ],
  2: [
    Quiz(
        'What does speed describe?',
        [
          'The direction of an object',
          'How fast an object moves',
          'The distance traveled in a particular direction',
          'The change in an object’s direction'
        ],
        1,
        'Speed describes how fast an object moves. Direction is part of velocity, not speed.',
        2),
    Quiz(
        'What extra information does velocity include aside from speed?',
        ['Time', 'Distance', 'Direction', 'Acceleration'],
        2,
        'Velocity includes direction in addition to speed. Time, distance, and acceleration are separate quantities.',
        2),
    Quiz(
        'Which of the following movement descriptions includes direction?',
        ['25 m/s', '10 m/s', '15 m/s', '25 m/s east'],
        3,
        '25 m/s east includes direction, so it is a velocity. The others give only a magnitude.',
        2),
    Quiz(
        'A Bachelor Tours vehicle travels at 25 m/s east. Is this an example of speed or velocity?',
        ['Distance', 'Speed', 'Velocity', 'Time'],
        2,
        '25 m/s east is velocity because it gives both speed and direction.',
        2),
    Quiz(
        'Can an object have constant speed but changing velocity?',
        [
          'No, because speed and velocity are always the same.',
          'Yes, when the object changes direction while maintaining constant speed.',
          'No, because changing direction means the object must stop.',
          'Yes, but only when the object increases its speed.'
        ],
        1,
        'A change in direction changes velocity even if speed stays the same.',
        2),
  ],
  3: [
    Quiz(
        'A box is pushed with 30 N to the left and 10 N to the right. The mass of the box is 5 kg. What is its acceleration?',
        [
          '2 m/s² to the right',
          '4 m/s² to the right',
          '6 m/s² to the left',
          '8 m/s² to the right'
        ],
        1,
        'Net force: 30 N − 10 N = 20 N to the right. a = 20 / 5 = 4 m/s² to the right.',
        3),
    Quiz(
        'A 10 kg cart experiences a net force of 50 N. What is its acceleration?',
        ['2 m/s²', '5 m/s²', '10 m/s²', '500 m/s²'],
        1,
        'Newton’s Second Law: a = Fnet / m = 50 / 10 = 5 m/s².',
        3),
    Quiz(
        'Two students push a box to the right with 20 N and 30 N. What is the total force if both push in the same direction?',
        ['10 N', '20 N', '30 N', '50 N'],
        3,
        'Forces in the same direction add: 20 + 30 = 50 N to the right.',
        3),
    Quiz(
        'A 15 kg cart experiences a net force of 45 N to the left. What is its acceleration?',
        [
          '3 m/s² to the left',
          '3 m/s² to the right',
          '15 m/s² to the left',
          '15 m/s² to the right'
        ],
        0,
        'a = Fnet / m = 45 / 15 = 3 m/s² to the left.',
        3),
    Quiz(
        'Two cars experience the same net force of 80 N. Car A has a mass of 10 kg, while Car B has a mass of 40 kg. Which car has greater acceleration?',
        [
          'Car A',
          'Car B',
          'Both have the same acceleration',
          'Neither car accelerates'
        ],
        0,
        'Same force: Car A gets a = 80 / 10 = 8 m/s², while Car B gets a = 80 / 40 = 2 m/s².',
        3),
  ],
  4: [
    Quiz(
        'What does positive acceleration indicate when an object moves in the positive direction?',
        [
          'Its velocity becomes more positive.',
          'Its velocity becomes zero immediately.',
          'Its mass increases.',
          'Its direction must change.'
        ],
        0,
        'Positive acceleration points in the positive direction, so velocity becomes more positive.',
        4),
    Quiz(
        'A car moving forward increases its velocity from 5 m/s to 15 m/s. What type of acceleration does it experience, assuming forward is positive?',
        [
          'Negative acceleration',
          'Zero acceleration',
          'Positive acceleration',
          'No acceleration'
        ],
        2,
        'The car speeds up in the positive direction, so its acceleration is positive.',
        4),
    Quiz(
        'A vehicle starts from rest and reaches 12 m/s in 4 seconds. What is its acceleration?',
        ['2 m/s²', '3 m/s²', '4 m/s²', '6 m/s²'],
        1,
        'a = (12 − 0) / 4 = 3 m/s².',
        4),
    Quiz(
        'Which situation represents positive acceleration when forward is the positive direction?',
        [
          'A car moving forward speeds up.',
          'A car moving forward slows down.',
          'A car remains at rest.',
          'A car moves forward at constant velocity.'
        ],
        0,
        'Speeding up in the positive direction means velocity increases, so acceleration is positive.',
        4),
    Quiz(
        'A student observes that a car’s velocity changes from +6 m/s to +14 m/s. What conclusion should the student make?',
        [
          'The car experiences zero acceleration.',
          'The car experiences negative acceleration.',
          'The car experiences positive acceleration.',
          'The car does not change its velocity.'
        ],
        2,
        'Velocity increases from +6 m/s to +14 m/s, so the change is positive and acceleration is positive.',
        4),
  ],
  5: [
    Quiz(
        'A car’s velocity changes from 8 m/s to 18 m/s while moving in the positive direction. What is the sign of its acceleration?',
        [
          'Positive acceleration',
          'Negative acceleration',
          'Zero acceleration',
          'No acceleration because it moves'
        ],
        0,
        'Velocity increases in the positive direction, so acceleration is positive.',
        5),
    Quiz(
        'A bus moves in the positive direction and slows from 28 m/s to 12 m/s. What is happening?',
        [
          'It speeds up with positive acceleration',
          'It slows down with negative acceleration',
          'It keeps a constant speed',
          'It immediately moves backward'
        ],
        1,
        'It slows down, so its acceleration points opposite its positive velocity.',
        5),
    Quiz(
        'A skateboarder moves left at −4 m/s and has an acceleration of −3 m/s². What happens to the skateboarder’s speed?',
        [
          'The speed increases while moving left',
          'The speed decreases while moving left',
          'The skateboarder remains at rest',
          'The skateboarder must turn right immediately'
        ],
        0,
        'Velocity and acceleration are both negative, so they point in the same direction. The skateboarder speeds up while moving left.',
        5),
    Quiz(
        'An object moving in the positive direction can have negative acceleration while its speed decreases.',
        ['True', 'False'],
        0,
        'Acceleration opposite the velocity reduces the object’s speed.',
        5),
    Quiz(
        'Negative acceleration always means that an object is slowing down, regardless of its direction of motion.',
        ['True', 'False'],
        1,
        'If velocity is also negative, negative acceleration can make the object speed up.',
        5),
  ],
  6: [
    Quiz(
        'What is usually placed on the x-axis of a velocity–time graph?',
        ['Velocity', 'Time', 'Distance', 'Acceleration'],
        1,
        'Time always runs along the horizontal x-axis.',
        6),
    Quiz(
        'What is placed on the y-axis of a velocity–time graph?',
        ['Time', 'Velocity', 'Mass', 'Distance'],
        1,
        'Velocity is plotted on the vertical y-axis.',
        6),
    Quiz(
        'What is the velocity at 3 s?',
        ['0 m/s', '5 m/s', '10 m/s', '15 m/s'],
        2,
        'The graph is horizontal at 10 m/s, so the velocity at 3 s is 10 m/s.',
        6),
    Quiz(
        'What is the acceleration (slope) of the graph?',
        ['2 m/s²', '4 m/s²', '5 m/s²', '20 m/s²'],
        1,
        'The slope is (20 − 0) / 5 = 4 m/s².',
        6),
    Quiz(
        'What does the slope of the graph show?',
        [
          'Positive acceleration',
          'Negative acceleration',
          'Zero time',
          'Constant acceleration only'
        ],
        1,
        'The line falls from 25 m/s to 5 m/s, so its slope and acceleration are negative.',
        6),
  ],
  7: [
    Quiz(
        'A motorcycle increases its velocity from 12 m/s to 24 m/s while moving east. What happens to its motion?',
        [
          'It experiences acceleration.',
          'It moves at constant velocity.',
          'It has zero acceleration.',
          'It changes direction only.'
        ],
        0,
        'Increasing velocity means the motorcycle is accelerating.',
        7),
    Quiz(
        'A bus travels east at 15 m/s, then slows to 6 m/s while continuing east. Which statement describes its motion?',
        [
          'Its speed and direction both increase.',
          'Its velocity changes because its speed decreases.',
          'Its velocity stays constant.',
          'It immediately moves west.'
        ],
        1,
        'Slowing down changes velocity even though the direction stays the same.',
        7),
    Quiz(
        "A cyclist travels around a curved path at a constant speed of 8 m/s. Why is the cyclist accelerating?",
        [
          "The cyclist's mass increases.",
          "The cyclist's speed must increase.",
          "The cyclist's direction changes.",
          "The cyclist's time stops changing."
        ],
        2,
        'A change in direction is a change in velocity, so the cyclist accelerates.',
        7),
    Quiz(
        'A ball that changes direction after bouncing off a wall has a change in velocity, even if its speed stays the same.',
        ['True', 'False'],
        0,
        'Direction is part of velocity, so changing direction changes velocity.',
        7),
    Quiz(
        'An airplane moving in a straight line at constant velocity is accelerating because it is moving quickly.',
        ['True', 'False'],
        1,
        'Constant velocity means zero acceleration, no matter how fast the object moves.',
        7),
  ],
  8: [
    Quiz(
        'Which statement best describes acceleration?',
        [
          'Change in velocity over time',
          'Distance traveled over time',
          'Total distance from the starting point',
          'The amount of matter in an object'
        ],
        0,
        'Acceleration is the rate of change of velocity.',
        8),
    Quiz(
        'A car changes velocity from 8 m/s to 28 m/s in 4 s. What is its acceleration?',
        ['4 m/s²', '5 m/s²', '6 m/s²', '7 m/s²'],
        1,
        'a = (28 − 8) / 4 = 5 m/s².',
        8),
    Quiz(
        'What is the SI unit of acceleration?',
        ['m/s', 'm/s²', 'm²/s', 'kg·m/s²'],
        1,
        'Acceleration is measured in m/s².',
        8),
    Quiz(
        'A motorcycle slows from 24 m/s to 12 m/s in 3 s. What is its acceleration?',
        ['−4 m/s²', '4 m/s²', '−12 m/s²', '12 m/s²'],
        0,
        'a = (12 − 24) / 3 = −4 m/s².',
        8),
    Quiz(
        'On a velocity–time graph, what does a horizontal line indicate?',
        [
          'Velocity increases steadily',
          'Velocity decreases steadily',
          'Acceleration increases steadily',
          'Velocity remains constant'
        ],
        3,
        'A flat line has zero slope, so velocity is constant.',
        8),
    Quiz(
        'Which choice lists situations that involve acceleration?',
        [
          'A car speeds up in a straight line',
          'A bicycle turns at constant speed',
          'A bus slows down while moving straight',
          'All three situations'
        ],
        3,
        'Speeding up, slowing down, and turning all change velocity.',
        8),
    Quiz(
        'A vehicle travels around a turn at constant speed. Has its velocity changed?',
        ['Yes', 'No'],
        0,
        'Turning changes direction, and direction is part of velocity.',
        8),
    Quiz(
        'An object with zero acceleration must be completely at rest.',
        ['True', 'False'],
        1,
        'Zero acceleration also describes an object moving at constant velocity.',
        8),
    Quiz(
        'A train starts at 6 m/s and accelerates at 2 m/s² for 5 s. What is its final velocity?',
        ['12 m/s', '16 m/s', '20 m/s', '30 m/s'],
        1,
        'vf = vi + at = 6 + (2 × 5) = 16 m/s.',
        8),
    Quiz(
        'A velocity–time graph drops from 18 m/s to 6 m/s in 4 s. What is its slope?',
        ['−6 m/s²', '−3 m/s²', '3 m/s²', '6 m/s²'],
        1,
        'The slope is acceleration: (6 − 18) / 4 = −3 m/s².',
        8),
  ],
};

const Map<String, String> _quizQuestionsTl = {
  'What does acceleration describe?': 'Ano ang inilalarawan ng acceleration?',
  'Which situation shows a bao-bao accelerating?':
      'Aling sitwasyon ang nagpapakita na nag-aaccelerate ang bao-bao?',
  'A bao-bao increases its velocity from 5 m/s to 10 m/s. What happens to its motion?':
      'Tumataas ang velocity ng bao-bao mula 5 m/s patungong 10 m/s. Ano ang nangyayari sa paggalaw nito?',
  'A bao-bao moves at 20 m/s and turns right while maintaining the same speed. Is it accelerating?':
      'Gumagalaw ang bao-bao sa 20 m/s at lumiliko pakanan habang pareho ang bilis. Nag-aaccelerate ba ito?',
  'Which statement best explains why slowing down is also acceleration?':
      'Aling pahayag ang pinakamahusay na nagpapaliwanag kung bakit ang pagbagal ay acceleration din?',
  'A motorcycle changes from 5 m/s to 15 m/s in 5 seconds. What is its acceleration?':
      'Nagbago ang bilis ng motorsiklo mula 5 m/s hanggang 15 m/s sa loob ng 5 segundo. Ano ang akselerasyon nito?',
  'A car speeds up from 0 m/s to 20 m/s in 4 seconds. What is its acceleration?':
      'Bumilis ang kotse mula 0 m/s hanggang 20 m/s sa loob ng 4 na segundo. Ano ang akselerasyon nito?',
  'A train slows from 30 m/s to 10 m/s in 10 seconds. What is its acceleration?':
      'Bumagal ang tren mula 30 m/s hanggang 10 m/s sa loob ng 10 segundo. Ano ang akselerasyon nito?',
  'An object moves with constant velocity. Its acceleration is…':
      'Gumagalaw ang bagay sa hindi nagbabagong bilis. Ano ang akselerasyon nito?',
  'Which situation describes negative acceleration?':
      'Aling sitwasyon ang naglalarawan ng negatibong akselerasyon?',
  'Which is the unit of acceleration?': 'Alin ang yunit ng akselerasyon?',
  'A cyclist speeds up from 2 m/s to 8 m/s in 3 seconds. What is the acceleration?':
      'Bumilis ang siklista mula 2 m/s hanggang 8 m/s sa loob ng 3 segundo. Ano ang akselerasyon nito?',
  'A runner speeds up from 0 to 6 m/s in 2 seconds. What is the acceleration?':
      'Bumilis ang mananakbo mula 0 hanggang 6 m/s sa loob ng 2 segundo. Ano ang akselerasyon nito?',
  'Starting from rest, an object accelerates at 3 m/s² for 4 seconds. What is its final velocity?':
      'Mula sa pahinga, bumilis ang bagay nang 3 m/s² sa loob ng 4 na segundo. Ano ang huling bilis nito?',
  'Acceleration tells us how quickly ___ changes.':
      'Ipinapakita ng akselerasyon kung gaano kabilis nagbabago ang ___.',
  'A box is pushed with 30 N to the left and 10 N to the right. The mass of the box is 5 kg. What is its acceleration?':
      'Itinulak ang kahon — 30 N pakaliwa at 10 N pakanan. Ang masa ng kahon ay 5 kg. Ano ang akselerasyon nito?',
  'A 10 kg cart experiences a net force of 50 N. What is its acceleration?':
      'Ang 10 kg na kariton ay may net force na 50 N. Ano ang akselerasyon nito?',
  'Two students push a box to the right with 20 N and 30 N. What is the total force if both push in the same direction?':
      'Dalawang estudyante ang nagtutulak ng kahon pakanan — 20 N at 30 N. Ano ang kabuuang puwersa kung iisa ang direksyon nila?',
  'A 15 kg cart experiences a net force of 45 N to the left. What is its acceleration?':
      'Ang 15 kg na kariton ay may net force na 45 N pakaliwa. Ano ang akselerasyon nito?',
  'Two cars experience the same net force of 80 N. Car A has a mass of 10 kg, while Car B has a mass of 40 kg. Which car has greater acceleration?':
      'Dalawang kotse may parehong net force na 80 N. Ang Kotse A ay 10 kg, ang Kotse B ay 40 kg. Aling kotse ang mas malaki ang akselerasyon?',
  'A car’s velocity changes from 8 m/s to 18 m/s while moving in the positive direction. What is the sign of its acceleration?':
      'Ang bilis ng kotse ay nagbabago mula 8 m/s hanggang 18 m/s habang gumagalaw sa positibong direksyon. Ano ang tanda ng acceleration nito?',
  'A bus moves in the positive direction and slows from 28 m/s to 12 m/s. What is happening?':
      'Gumagalaw sa positibong direksyon ang bus at bumabagal mula 28 m/s hanggang 12 m/s. Ano ang nangyayari?',
  'A skateboarder moves left at −4 m/s and has an acceleration of −3 m/s². What happens to the skateboarder’s speed?':
      'Gumagalaw pakaliwa ang skateboarder sa −4 m/s at may acceleration na −3 m/s². Ano ang mangyayari sa bilis ng skateboarder?',
  'An object moving in the positive direction can have negative acceleration while its speed decreases.':
      'Ang bagay na gumagalaw sa positibong direksyon ay maaaring may negatibong acceleration habang bumabagal ang bilis nito.',
  'Negative acceleration always means that an object is slowing down, regardless of its direction of motion.':
      'Ang negatibong acceleration ay laging nangangahulugang bumabagal ang bagay, anuman ang direksyon ng paggalaw nito.',
  'What is usually placed on the x-axis of a velocity–time graph?':
      'Ano ang karaniwang nakalagay sa x-axis ng velocity–time graph?',
  'What is placed on the y-axis of a velocity–time graph?':
      'Ano ang nakalagay sa y-axis ng velocity–time graph?',
  'What is the velocity at 3 s?': 'Ano ang velocity sa 3 segundo?',
  'What is the acceleration (slope) of the graph?':
      'Ano ang akselerasyon (slope) ng graph?',
  'What does the slope of the graph show?':
      'Ano ang ipinapakita ng slope ng graph?',
  'What does speed describe?': 'Ano ang inilalarawan ng speed?',
  'What extra information does velocity include aside from speed?':
      'Anong karagdagang impormasyon ang kasama sa velocity bukod sa speed?',
  'Which of the following movement descriptions includes direction?':
      'Alin sa mga sumusunod na paglalarawan ng paggalaw ang may direksyon?',
  'A Bachelor Tours vehicle travels at 25 m/s east. Is this an example of speed or velocity?':
      'Ang sasakyan ng Bachelor Tours ay bumibiyahe sa 25 m/s silangan. Ito ba ay halimbawa ng speed o velocity?',
  'Can an object have constant speed but changing velocity?':
      'Maaari bang hindi nagbabago ang speed ng isang bagay pero nagbabago ang velocity nito?',
  'What does positive acceleration indicate when an object moves in the positive direction?':
      'Ano ang ipinapahiwatig ng positibong akselerasyon kapag gumagalaw ang bagay sa positibong direksyon?',
  'A car moving forward increases its velocity from 5 m/s to 15 m/s. What type of acceleration does it experience, assuming forward is positive?':
      'Bumibilis ang kotse pasulong mula 5 m/s hanggang 15 m/s. Anong uri ng akselerasyon ang nararanasan nito, kung positibo ang pasulong na direksyon?',
  'A vehicle starts from rest and reaches 12 m/s in 4 seconds. What is its acceleration?':
      'Mula sa pahinga, umabot ang sasakyan sa 12 m/s sa loob ng 4 na segundo. Ano ang akselerasyon nito?',
  'Which situation represents positive acceleration when forward is the positive direction?':
      'Aling sitwasyon ang naglalarawan ng positibong akselerasyon kung positibo ang pasulong na direksyon?',
  'A student observes that a car’s velocity changes from +6 m/s to +14 m/s. What conclusion should the student make?':
      'Napansin ng estudyante na nagbago ang velocity ng kotse mula +6 m/s hanggang +14 m/s. Ano ang dapat niyang kongklusyon?',
  'A motorcycle increases its velocity from 12 m/s to 24 m/s while moving east. What happens to its motion?':
      'Tumataas ang velocity ng motorsiklo mula 12 m/s hanggang 24 m/s habang gumagalaw pasilangan. Ano ang nangyayari sa paggalaw nito?',
  'A bus travels east at 15 m/s, then slows to 6 m/s while continuing east. Which statement describes its motion?':
      'Bumibiyahe ang bus pasilangan sa 15 m/s, pagkatapos bumagal sa 6 m/s habang pasilangan pa rin. Aling pahayag ang naglalarawan sa paggalaw nito?',
  "A cyclist travels around a curved path at a constant speed of 8 m/s. Why is the cyclist accelerating?":
      'Umiikot ang siklista sa kurbadong daan sa hindi nagbabagong bilis na 8 m/s. Bakit nag-aaccelerate ang siklista?',
  'A ball that changes direction after bouncing off a wall has a change in velocity, even if its speed stays the same.':
      'Ang bolang nagbabago ng direksyon pagkatapos tumama sa pader ay may pagbabago sa velocity, kahit pareho ang bilis nito.',
  'An airplane moving in a straight line at constant velocity is accelerating because it is moving quickly.':
      'Ang eroplanong gumagalaw nang tuwid sa hindi nagbabagong velocity ay nag-aaccelerate dahil mabilis ito.',
};
const Map<String, String> _quizWordsTl = {
  'The distance traveled by an object':
      'Ang distansyang nilakbay ng isang bagay',
  'The rate of change of velocity over time':
      'Ang rate ng pagbabago ng velocity sa paglipas ng panahon',
  'The total time an object moves':
      'Ang kabuuang oras na gumagalaw ang isang bagay',
  'The position of an object on a road':
      'Ang posisyon ng isang bagay sa kalsada',
  'A bao-bao remains parked beside the road.':
      'Nananatiling nakaparada ang bao-bao sa tabi ng kalsada.',
  'A bao-bao travels straight at a steady velocity.':
      'Dumadaan nang tuwid ang bao-bao sa hindi nagbabagong velocity.',
  'A bao-bao slows down as it approaches a stop.':
      'Bumabagal ang bao-bao habang papalapit sa hinto.',
  'A bao-bao remains in the same position.':
      'Nananatili ang bao-bao sa parehong posisyon.',
  'It speeds up.': 'Bumibilis ito.',
  'It slows down.': 'Bumabagal ito.',
  'It remains at rest.': 'Nananatili itong nakapahinga.',
  'It maintains a constant velocity.': 'Nananatili ang velocity nito.',
  'No, because its speed remains the same.':
      'Hindi, dahil pareho ang bilis nito.',
  'No, because it is still moving.': 'Hindi, dahil gumagalaw pa rin ito.',
  'Yes, because its direction changes.':
      'Oo, dahil nagbabago ang direksyon nito.',
  'Yes, because its speed becomes zero.':
      'Oo, dahil nagiging sero ang bilis nito.',
  'Acceleration happens only when an object moves faster.':
      'Nangyayari lamang ang acceleration kapag bumibilis ang isang bagay.',
  "Slowing down changes an object's velocity over time.":
      'Binabago ng pagbagal ang velocity ng isang bagay sa paglipas ng panahon.',
  'An object must stop before it accelerates.':
      'Kailangang huminto ang isang bagay bago ito mag-accelerate.',
  'Acceleration happens only when an object changes its position.':
      'Nangyayari lamang ang acceleration kapag nagbabago ang posisyon ng isang bagay.',
  'Zero': 'Sero',
  'Positive': 'Positibo',
  'Negative': 'Negatibo',
  'Infinite': 'Walang hanggan',
  'An object speeding up': 'Bagay na bumibilis',
  'An object slowing down': 'Bagay na bumabagal',
  'An object at constant speed': 'Bagay na hindi nagbabago ang bilis',
  'An object at rest': 'Bagay na nakahinto',
  'Position': 'Posisyon',
  'Velocity': 'Velocity',
  'Speed': 'Bilis',
  'Direction': 'Direksyon',
  'Acceleration': 'Akselerasyon',
  'Mass': 'Masa',
  'Distance': 'Distansiya',
  '2 m/s² to the right': '2 m/s² pakanan',
  '4 m/s² to the right': '4 m/s² pakanan',
  '8 m/s² to the right': '8 m/s² pakanan',
  '6 m/s² to the left': '6 m/s² pakaliwa',
  '3 m/s² to the left': '3 m/s² pakaliwa',
  '3 m/s² to the right': '3 m/s² pakanan',
  '15 m/s² to the left': '15 m/s² pakaliwa',
  '15 m/s² to the right': '15 m/s² pakanan',
  'Car A': 'Kotse A',
  'Car B': 'Kotse B',
  'Both have the same acceleration': 'Pareho lang ang akselerasyon',
  'Neither car accelerates': 'Wala sa dalawang kotse ang bumibilis',
  'True': 'Totoo',
  'False': 'Mali',
  'Positive acceleration': 'Positibong acceleration',
  'Zero acceleration': 'Serong acceleration',
  'No acceleration because it moves': 'Walang acceleration kahit gumagalaw ito',
  'It speeds up with positive acceleration':
      'Bumibilis: positibong acceleration',
  'It slows down with negative acceleration':
      'Bumabagal: negatibong acceleration',
  'It keeps a constant speed': 'Hindi nagbabago ang bilis nito',
  'It immediately moves backward': 'Agad itong gumagalaw pabalik',
  'The speed increases while moving left':
      'Bumibilis ang bilis habang gumagalaw pakaliwa',
  'The speed decreases while moving left':
      'Bumabagal ang bilis habang gumagalaw pakaliwa',
  'The skateboarder remains at rest': 'Hindi gumagalaw ang skateboarder',
  'The skateboarder must turn right immediately':
      'Dapat agad lumiko pakanan ang skateboarder',
  'No movement': 'Walang paggalaw',
  'Negative time': 'Negatibong oras',
  'Time': 'Oras',
  'Increasing velocity': 'Tumataas na velocity',
  'Constant velocity': 'Hindi nagbabagong velocity',
  'Decreasing velocity': 'Bumabagang velocity',
  'Changing mass': 'Pagbabago ng masa',
  'Constant acceleration only': 'Pare-parehong acceleration lang',
  'The direction of an object': 'Ang direksyon ng isang bagay',
  'How fast an object moves': 'Gaano kabilis gumalaw ang isang bagay',
  'The distance traveled in a particular direction':
      'Ang distansyang nilakbay sa isang partikular na direksyon',
  'The change in an object’s direction':
      'Ang pagbabago ng direksyon ng isang bagay',
  '25 m/s east': '25 m/s silangan',
  '0 m/s': '0 m/s',
  '5 m/s': '5 m/s',
  '10 m/s': '10 m/s',
  '15 m/s': '15 m/s',
  '2 m/s²': '2 m/s²',
  '4 m/s²': '4 m/s²',
  '5 m/s²': '5 m/s²',
  '20 m/s²': '20 m/s²',
  'No, because speed and velocity are always the same.':
      'Hindi, dahil laging pareho ang speed at velocity.',
  'Yes, when the object changes direction while maintaining constant speed.':
      'Oo, kapag nagbabago ang direksyon ng bagay habang hindi nagbabago ang speed.',
  'No, because changing direction means the object must stop.':
      'Hindi, dahil kapag nagbago ang direksyon, kailangang huminto ang bagay.',
  'Yes, but only when the object increases its speed.':
      'Oo, pero kapag tumaas lang ang speed ng bagay.',
  'Its velocity becomes more positive.':
      'Tumataas ang velocity nito sa positibong direksyon.',
  'Its velocity becomes zero immediately.':
      'Agad na nagiging sero ang velocity nito.',
  'Its mass increases.': 'Tumataas ang masa nito.',
  'Its direction must change.': 'Kailangang magbago ang direksyon nito.',
  'Negative acceleration': 'Negatibong acceleration',
  'No acceleration': 'Walang acceleration',
  'A car moving forward speeds up.': 'Bumibilis ang kotse habang pasulong.',
  'A car moving forward slows down.': 'Bumabagal ang kotse habang pasulong.',
  'A car remains at rest.': 'Nananatiling nakahinto ang kotse.',
  'A car moves forward at constant velocity.':
      'Gumagalaw pasulong ang kotse sa hindi nagbabagong velocity.',
  'The car experiences zero acceleration.': 'Walang akselerasyon ang kotse.',
  'The car experiences negative acceleration.':
      'Negatibo ang akselerasyon ng kotse.',
  'The car experiences positive acceleration.':
      'Positibo ang akselerasyon ng kotse.',
  'The car does not change its velocity.':
      'Hindi nagbabago ang velocity ng kotse.',
  'It experiences acceleration.': 'May akselerasyon ito.',
  'It moves at constant velocity.':
      'Gumagalaw ito sa hindi nagbabagong velocity.',
  'It has zero acceleration.': 'Sero ang akselerasyon nito.',
  'It changes direction only.': 'Nagbabago lamang ang direksyon nito.',
  'Its speed and direction both increase.':
      'Tumataas ang bilis at direksyon nito.',
  'Its velocity changes because its speed decreases.':
      'Nagbabago ang velocity dahil bumababa ang speed nito.',
  'Its velocity stays constant.': 'Hindi nagbabago ang velocity nito.',
  'It immediately moves west.': 'Agad itong gumagalaw pakanluran.',
  "The cyclist's mass increases.": 'Tumataas ang masa ng siklista.',
  "The cyclist's speed must increase.":
      'Kailangang tumaas ang bilis ng siklista.',
  "The cyclist's direction changes.": 'Nagbabago ang direksyon ng siklista.',
  "The cyclist's time stops changing.":
      'Humihinto ang pagbabago ng oras ng siklista.',
};
const Map<String, String> _quizExplanationsTl = {
  'Acceleration is the rate of change of velocity over time.':
      'Ang acceleration ay ang rate ng pagbabago ng velocity sa paglipas ng panahon.',
  'Slowing down changes velocity, so the bao-bao is accelerating.':
      'Ang pagbagal ay pagbabago ng velocity, kaya nag-aaccelerate ang bao-bao.',
  'Velocity increases from 5 m/s to 10 m/s, so the bao-bao speeds up.':
      'Tumataas ang velocity mula 5 m/s patungong 10 m/s, kaya bumibilis ang bao-bao.',
  'A change in direction is a change in velocity, so the bao-bao is accelerating even at constant speed.':
      'Ang pagbabago ng direksyon ay pagbabago ng velocity, kaya nag-aaccelerate ang bao-bao kahit pareho ang bilis.',
  'Slowing down changes velocity over time, so it is acceleration.':
      'Binabago ng pagbagal ang velocity sa paglipas ng panahon, kaya ito ay acceleration.',
  'a = (15 − 5) / 5 = 2 m/s²': 'a = (15 − 5) / 5 = 2 m/s²',
  'a = (20 − 0) / 4 = 5 m/s²': 'a = (20 − 0) / 4 = 5 m/s²',
  'a = (10 − 30) / 10 = −2 m/s². The negative sign means it is slowing down.':
      'a = (10 − 30) / 10 = −2 m/s². Ipinapakita ng negatibong tanda na bumabagal ito.',
  'Constant velocity means no change in velocity, so acceleration is zero.':
      'Walang pagbabago sa bilis kapag pare-pareho ito, kaya sero ang akselerasyon.',
  'Slowing down means velocity decreases, which is negative acceleration.':
      'Bumababa ang bilis kapag bumabagal, kaya negatibo ang akselerasyon.',
  'Acceleration is change in velocity (m/s) per second, so m/s².':
      'Pagbabago ng bilis (m/s) bawat segundo ang akselerasyon, kaya m/s² ang yunit nito.',
  'a = (8 − 2) / 3 = 2 m/s²': 'a = (8 − 2) / 3 = 2 m/s²',
  'a = (6 − 0) / 2 = 3 m/s²': 'a = (6 − 0) / 2 = 3 m/s²',
  'vf = vi + a × t = 0 + 3 × 4 = 12 m/s':
      'vf = vi + a × t = 0 + 3 × 4 = 12 m/s',
  'Acceleration is the rate of change of velocity.':
      'Ang akselerasyon ay bilis ng pagbabago ng velocity.',
  'Net force: 30 N − 10 N = 20 N to the right. a = 20 / 5 = 4 m/s² to the right.':
      'Net force: 30 N − 10 N = 20 N pakanan. a = 20 / 5 = 4 m/s² pakanan.',
  'Newton’s Second Law: a = Fnet / m = 50 / 10 = 5 m/s².':
      'Ikalawang Batas ni Newton: a = Fnet / m = 50 / 10 = 5 m/s².',
  'Forces in the same direction add: 20 + 30 = 50 N to the right.':
      'Nagdaragdag ang mga puwersa sa iisang direksyon: 20 + 30 = 50 N pakanan.',
  'a = Fnet / m = 45 / 15 = 3 m/s² to the left.':
      'a = Fnet / m = 45 / 15 = 3 m/s² pakaliwa.',
  'Same force: Car A gets a = 80 / 10 = 8 m/s², while Car B gets a = 80 / 40 = 2 m/s².':
      'Parehong puwersa: Kotse A — a = 80 / 10 = 8 m/s², Kotse B — a = 80 / 40 = 2 m/s².',
  'Velocity increases in the positive direction, so acceleration is positive.':
      'Tumataas ang velocity sa positibong direksyon, kaya positibo ang acceleration.',
  'It slows down, so its acceleration points opposite its positive velocity.':
      'Bumabagal ito, kaya ang acceleration nito ay nakatuturo sa kabaligtaran ng positibong velocity nito.',
  'Velocity and acceleration are both negative, so they point in the same direction. The skateboarder speeds up while moving left.':
      'Parehong negatibo ang velocity at acceleration, kaya iisa ang direksiyon ng mga ito. Bibilis ang skateboarder habang gumagalaw pakaliwa.',
  'Acceleration opposite the velocity reduces the object’s speed.':
      'Ang acceleration na kabaligtaran ng velocity ay pumapabagal sa bilis ng bagay.',
  'If velocity is also negative, negative acceleration can make the object speed up.':
      'Kung negatibo rin ang velocity (gumagalaw pakaliwa), maaaring mapabilis ng negatibong acceleration ang bagay.',
  'Time always runs along the horizontal x-axis.':
      'Ang oras ay laging nasa pahalang na x-axis.',
  'Velocity is plotted on the vertical y-axis.':
      'Ang velocity ang nakalagay sa patayong y-axis.',
  'Velocity increases with time, giving a positive slope.':
      'Tumataas ang velocity habang tumatagal, kaya pataas ang guhit.',
  'A horizontal velocity–time line has zero slope and constant velocity.':
      'Ang pahalang na guhit sa velocity–time graph ay may serong slope at hindi nagbabagong velocity.',
  'Velocity decreases over time, so the slope is negative.':
      'Bumababa ang velocity habang tumatagal, kaya negatibo ang slope.',
  'Speed describes how fast an object moves. Direction is part of velocity, not speed.':
      'Inilalarawan ng speed kung gaano kabilis gumalaw ang isang bagay. Ang direksyon ay bahagi ng velocity, hindi ng speed.',
  'Velocity includes direction in addition to speed. Time, distance, and acceleration are separate quantities.':
      'Kasama sa velocity ang direksyon bukod sa speed. Ang oras, distansiya, at acceleration ay magkakaibang dami.',
  '25 m/s east includes direction, so it is a velocity. The others give only a magnitude.':
      'May direksyon ang 25 m/s silangan, kaya ito ay velocity. Ang iba ay magnitude lamang.',
  '25 m/s east is velocity because it gives both speed and direction.':
      'Ang 25 m/s silangan ay velocity dahil may speed at direksyon ito.',
  'A change in direction changes velocity even if speed stays the same.':
      'Nagbabago ang velocity kapag nagbago ang direksyon, kahit pareho ang speed.',
  'Positive acceleration points in the positive direction, so velocity becomes more positive.':
      'Nakatuturo sa positibong direksyon ang positibong akselerasyon, kaya tumataas ang velocity sa positibong direksyon.',
  'The car speeds up in the positive direction, so its acceleration is positive.':
      'Bumibilis ang kotse sa positibong direksyon, kaya positibo ang akselerasyon nito.',
  'a = (12 − 0) / 4 = 3 m/s².': 'a = (12 − 0) / 4 = 3 m/s².',
  'Speeding up in the positive direction means velocity increases, so acceleration is positive.':
      'Ang pagbilis sa positibong direksyon ay nangangahulugang tumataas ang velocity, kaya positibo ang akselerasyon.',
  'Velocity increases from +6 m/s to +14 m/s, so the change is positive and acceleration is positive.':
      'Tumataas ang velocity mula +6 m/s hanggang +14 m/s, kaya positibo ang pagbabago at positibo ang akselerasyon.',
  'The graph is horizontal at 10 m/s, so the velocity at 3 s is 10 m/s.':
      'Pahalang ang graph sa 10 m/s, kaya 10 m/s ang velocity sa 3 segundo.',
  'The slope is (20 − 0) / 5 = 4 m/s².': 'Ang slope ay (20 − 0) / 5 = 4 m/s².',
  'The line falls from 25 m/s to 5 m/s, so its slope and acceleration are negative.':
      'Bumababa ang linya mula 25 m/s hanggang 5 m/s, kaya negatibo ang slope at akselerasyon.',
  'Increasing velocity means the motorcycle is accelerating.':
      'Ang pagtaas ng velocity ay nangangahulugang nag-aaccelerate ang motorsiklo.',
  'Slowing down changes velocity even though the direction stays the same.':
      'Nagbabago ang velocity kapag bumagal, kahit pareho ang direksyon.',
  'A change in direction is a change in velocity, so the cyclist accelerates.':
      'Ang pagbabago ng direksyon ay pagbabago ng velocity, kaya nag-aaccelerate ang siklista.',
  'Direction is part of velocity, so changing direction changes velocity.':
      'Bahagi ng velocity ang direksyon, kaya nagbabago ang velocity kapag nagbago ang direksyon.',
  'Constant velocity means zero acceleration, no matter how fast the object moves.':
      'Ang constant velocity ay sero ang akselerasyon, gaano man kabilis gumalaw ang bagay.',
};

class Level {
  final String name;
  final String desc;
  final Color color;
  final String nameTl;
  final String descTl;
  const Level(this.name, this.desc, this.color, this.nameTl, this.descTl);
  String nameFor(bool tagalog) => tagalog ? nameTl : name;
  String descFor(bool tagalog) => tagalog ? descTl : desc;
}

const List<Level> levels = [
  Level(
      'Beginner',
      'Learn acceleration basics, speed, velocity, and direction',
      C.green,
      'Baguhan',
      'Mga batayan ng akselerasyon, speed, velocity, at direksiyon'),
  Level(
      'Intermediate',
      'Apply net force, mass, and the acceleration formula',
      C.blue,
      'Katamtaman',
      'Ilapat ang netong puwersa, masa, at pormula ng akselerasyon'),
  Level(
      'Advanced',
      'Interpret acceleration signs and read velocity–time graphs',
      C.yellow,
      'Mas Mahirap',
      'Unawain ang mga tanda ng akselerasyon at basahin ang grap ng velocity–time'),
  Level(
      'Expert',
      'Apply acceleration ideas to real situations and mixed problems',
      C.orange,
      'Dalubhasa',
      'Ilapat ang mga ideya sa akselerasyon sa tunay na sitwasyon at halo-halong problema'),
];
