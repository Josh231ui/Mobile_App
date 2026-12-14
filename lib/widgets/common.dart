import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme.dart';

double clamp01(double v) => v < 0 ? 0.0 : (v > 1 ? 1.0 : v);

const Map<String, String> _tagalogUi = {
  'Learn': 'Matuto',
  'Explore': 'Mag-explore',
  'Practice': 'Magsanay',
  'Challenge': 'Hamon',
  'Difficulty': 'Antas',
  'Progress': 'Pag-unlad',
  'Learn Topics': 'Mga Paksa sa Pag-aaral',
  'Explore Topics': 'Tuklasin',
  'Settings': 'Mga Setting',
  'Review': 'Balikan',
  'Difficulties': 'Mga Antas',
  'Choose a Difficulty': 'Pumili ng Antas',
  'My Progress': 'Aking Pag-unlad',
  'Current Difficulty': 'Kasalukuyang Antas',
  'Difficulty Levels': 'Mga Antas ng Kahirapan',
  'Learning Progress': 'Pag-unlad sa Pag-aaral',
  'Lessons': 'Mga Aralin',
  'Problems solved': 'Mga Nalutas na Problema',
  'You are here': 'Nandito ka',
  'Complete all topics to unlock this difficulty.':
      'Tapusin ang lahat ng paksa upang mabuksan ang antas na ito.',
  'Acceleration Lab': 'Laboratoryo ng Akselerasyon',
  'What Happens If…?': 'Ano ang Mangyayari Kung…?',
  'Simulate a moving car': 'Gayahin ang galaw ng kotse',
  'Change acceleration and compare': 'Baguhin at paghambingin ang akselerasyon',
  'Solve acceleration problems': 'Lutasin ang mga problema sa akselerasyon',
  'Experiment with motion': 'Magsagawa ng eksperimento sa galaw',
  'Acceleration topics get more challenging at each level.':
      'Mas nagiging mahirap ang mga paksa sa bawat antas.',
  'Locked': 'Naka-lock',
  'Complete': 'Tapusin',
  'Finish': 'Tapusin',
  'Learn. Move. Accelerate!\n\nAn offline app for learning acceleration. Everything, including your progress, is stored on this device.':
      'Matuto. Gumalaw. Bumilis!\n\nIsang offline na app para matutuhan ang akselerasyon. Naka-save sa device na ito ang lahat, pati ang iyong pag-unlad.',
  'GO BACK': 'BUMALIK',
  'MARKED AS COMPLETE': 'NAKUMPLETO NA',
  'MARK AS COMPLETE': 'MARKAHAN BILANG TAPOS',
  'CONTINUE': 'IPAGPATULOY',
  'NEXT': 'SUSUNOD',
  'FINISH': 'TAPUSIN',
  'REVIEW': 'BALIKAN',
  'CHECK ANSWER': 'SURIIN ANG SAGOT',
  'NEXT PROBLEM': 'SUSUNOD NA PROBLEMA',
  'TRY AGAIN': 'SUBUKAN MULI',
  'REVIEW LESSON': 'BALIKAN ANG ARALIN',
  'BACK TO HOME': 'BUMALIK SA PANGUNAHING PAHINA',
  'Correct!': 'Tama!',
  'Not quite.': 'Hindi pa tama.',
  'Your Answer:': 'Iyong Sagot:',
  'Initial Velocity': 'Panimulang Bilis',
  'Acceleration': 'Akselerasyon',
  'Time': 'Oras',
  'Final Velocity': 'Huling Bilis',
  'Distance Traveled': 'Nilakbay na Distansiya',
  'Velocity vs Time': 'Bilis at Oras',
  'Pause': 'I-pause',
  'Reset': 'I-reset',
  'Problems solved:': 'Mga nalutas na problema:',
  'Acceleration Challenge': 'Hamon sa Akselerasyon',
  'CHALLENGE': 'HAMON',
  'Choose Game Mode:': 'Pumili ng Uri ng Laro:',
  'INDIVIDUAL': 'INDIBIDWAL',
  'Play on your own device': 'Maglaro sa sarili mong device',
  'PAIR': 'MAGKAPAREHA',
  'Share one device': 'Magbahagi sa isang device',
  'CLASSROOM': 'SILID-ARALAN',
  'Teacher projects the game\nTeams answer using cards':
      'Ipapakita ng guro ang laro\nSasagot ang mga grupo gamit ang card',
  'Player 1': 'Manlalaro 1',
  'Player 2': 'Manlalaro 2',
  'Team': 'Grupo',
  'PLAY AGAIN': 'MAGLARO MULI',
  'BACK TO MODES': 'BUMALIK SA MGA URI',
  'REVEAL ANSWER': 'IPAKITA ANG SAGOT',
  'SEE RESULTS': 'TINGNAN ANG RESULTA',
  'FINISH SESSION': 'TAPUSIN ANG SESYON',
  'Question': 'Tanong',
  'Quiz Result': 'Resulta ng Pagsusulit',
  'Score:': 'Iskor:',
  'Recommended Review:': 'Inirerekomendang Balikan:',
  'No review needed. You got every question right!':
      'Hindi na kailangang magbalik-aral. Tama ang lahat ng sagot mo!',
  'Type your answer as a number first.': 'Ilagay muna ang sagot bilang numero.',
  'Hint: use the formula  a = (vf − vi) / t':
      'Pahiwatig: gamitin ang pormulang a = (vf − vi) / t',
  'Sound': 'Tunog',
  'Animation': 'Animasyon',
  'Dark Mode': 'Madilim na Tema',
  'Text Size': 'Laki ng Teksto',
  'Small': 'Maliit',
  'Medium': 'Katamtaman',
  'Large': 'Malaki',
  'Reset Progress': 'I-reset ang Pag-unlad',
  'Reset progress?': 'I-reset ang pag-unlad?',
  'Cancel': 'Kanselahin',
  'About AccelLab': 'Tungkol sa AccelLab',
  'Language': 'Wika',
  'Choose a vehicle': 'Pumili ng sasakyan',
  'Real-Life Acceleration': 'Akselerasyon sa Tunay na Buhay',
  'Acceleration happens everywhere around us.':
      'Nangyayari ang akselerasyon sa paligid natin.',
  'Key Idea': 'Pangunahing Ideya',
  'Acceleration happens whenever velocity changes.':
      'May akselerasyon kapag palaging nagbabago ang velocity.',
  'This can happen by:': 'Maaaring mangyari ito sa mga sumusunod:',
  'Increasing speed': 'Pagpapabilis ng bilis',
  'Decreasing speed': 'Pagpapabagal ng bilis',
  'Changing direction': 'Pagbabago ng direksiyon',
  'Car': 'Kotse',
  'Bus': 'Bus',
  'Bicycle': 'Bisikleta',
  'Airplane': 'Eroplano',
  'Ball': 'Bol',
  'When a car starts moving and becomes faster, it accelerates.':
      'Kapag nagsimulang galaw ang kotse at naging mas mabilis, nakakabilis ito.',
  'When a bus slams down on its brakes, its velocity changes.':
      'Kapag pumutol nang bigla ang bus sa preno, nagbabago ang velocity nito.',
  'When a cyclist pedals harder, the bicycle can increase its velocity.':
      'Kapag mas malakas ang pagpupadyak ng siklista, makakabilis ang bisikleta.',
  'An airplane accelerates when it speeds up during takeoff.':
      'Nakakabilis ang eroplano kapag tumataas ang bilis nito sa paglilipad.',
  'A kicked ball changes its velocity as it moves.':
      'Nagbabago ang velocity ng binuktot na bol kapag ito ay nagagalaw.',
};

String l10n(BuildContext context, String english, [String? tagalog]) {
  if (!AppScope.of(context).tagalog) return english;
  return tagalog ?? _tagalogUi[english] ?? english;
}

class LanguageSwitchButton extends StatelessWidget {
  final AppState state;
  const LanguageSwitchButton({super.key, required this.state});

  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: Colors.white),
        onPressed: () => state.setTagalog(!state.tagalog),
        icon: const Icon(Icons.translate_rounded),
        label: Text(state.tagalog ? 'English' : 'Tagalog'),
      );
}

String fmt(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

// ---------------- navigation ----------------
Route<T> appRoute<T>(BuildContext context, Widget page) {
  final anim = AppScope.of(context).animation;
  return PageRouteBuilder<T>(
    transitionDuration:
        anim ? const Duration(milliseconds: 380) : Duration.zero,
    reverseTransitionDuration:
        anim ? const Duration(milliseconds: 260) : Duration.zero,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, a, __, child) {
      final curved = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(0.12, 0), end: Offset.zero)
                  .animate(curved),
          child: child,
        ),
      );
    },
  );
}

void go(BuildContext context, Widget page) {
  Navigator.of(context).push(appRoute<void>(context, page));
}

void goReplace(BuildContext context, Widget page) {
  Navigator.of(context).pushReplacement(appRoute<void>(context, page));
}

/// App-bar action that returns to the main app screen.
class SessionHomeButton extends StatelessWidget {
  const SessionHomeButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: l10n(context, 'Home', 'Tahanan'),
        icon: const Icon(Icons.home_rounded),
        onPressed: () =>
            Navigator.of(context).popUntil((route) => route.isFirst),
      );
}

// ---------------- basic widgets ----------------
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final background = color ?? cardColor(context);
    final alpha = (background.toARGB32() >> 24) & 0xff;
    final useDarkText =
        isDark(context) && alpha >= 240 && background.computeLuminance() >= .68;
    final box = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: useDarkText ? C.navy : null),
        child: child,
      ),
    );
    if (onTap == null) return box;
    return GestureDetector(onTap: onTap, child: box);
  }
}

/// Shared outer frame for session practice cards.
///
/// A thin gradient rim and soft shadow sit around a white-to-sky inner panel so
/// all session practices use the same card language.
class PracticeCardShell extends StatelessWidget {
  const PracticeCardShell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.scrollable = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// When the card is given a bounded height, keep its content scrollable so
  /// taller practice questions do not overflow on short screens.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [C.sky.withValues(alpha: .55), C.blue.withValues(alpha: .25)]
              : [C.blue, C.sky],
        ),
        boxShadow: [
          BoxShadow(
            color: (dark ? Colors.black : C.blue).withValues(alpha: .28),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: dark
                ? [Colors.black, const Color(0xFF101A30)]
                : [Colors.white, const Color(0xFFF3FAFF)],
          ),
          border: Border.all(
            color: dark ? Colors.white12 : Colors.white.withValues(alpha: .8),
          ),
        ),
        child: scrollable
            ? LayoutBuilder(
                builder: (context, constraints) {
                  final minHeight = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : 0.0;
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight),
                      child: child,
                    ),
                  );
                },
              )
            : child,
      ),
    );
  }
}

// Fades and slides a widget in. Use `index` to stagger a list of items.
class Reveal extends StatelessWidget {
  final int index;
  final Widget child;
  const Reveal({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!AppScope.of(context).animation) return child;
    final total = 380 + index * 90;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(index * 90 / total, 1, curve: Curves.easeOutCubic),
      builder: (_, v, ch) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: ch),
      ),
      child: child,
    );
  }
}

class AnimatedBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const AnimatedBar(
      {super.key, required this.value, this.color = C.green, this.height = 10});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamp01(value)),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color,
          backgroundColor: color.withValues(alpha: 0.18),
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  const PageHeader(this.title,
      {super.key, this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            if (subtitle != null)
              Text(subtitle!, style: TextStyle(color: subText(context))),
          ]),
        ),
        ...actions,
      ]),
    );
  }
}

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  const BigButton(this.label,
      {super.key, this.onTap, this.color = C.blue, this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withValues(alpha: 0.35),
          disabledForegroundColor: Colors.white70,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: onTap,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ]),
      ),
    );
  }
}

/// Unified challenge/quiz intro used by every session (1-8): a dark card
/// with a blue accent bar + title, grey description and a yellow START
/// button, followed by a row of dark stat chips.
class ChallengeIntroCard extends StatelessWidget {
  final String title;
  final String description;
  final String startLabel;
  final VoidCallback onStart;
  final List<String> stats;
  final VoidCallback? onHowToPlay;
  const ChallengeIntroCard({
    super.key,
    required this.title,
    required this.description,
    required this.startLabel,
    required this.onStart,
    required this.stats,
    this.onHowToPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF10192E),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 5,
              height: 34,
              margin: const EdgeInsets.only(right: 10, top: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF3E8EFA),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      height: 1.2)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(description,
              style: const TextStyle(
                  color: Color(0xFF9FB2CC), fontSize: 14.5, height: 1.45)),
          if (onHowToPlay != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onHowToPlay,
                icon: const Icon(Icons.help_outline_rounded, size: 18),
                label: Text(l10n(context, 'How to Play', 'Paano Laruin')),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFBFD4F2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF6C445),
                foregroundColor: C.navy,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(startLabel,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Row(children: [
        for (var i = 0; i < stats.length; i++)
          Expanded(
            child: Container(
              margin: EdgeInsets.only(right: i == stats.length - 1 ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF1E3053),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(stats[i],
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900)),
            ),
          ),
      ]),
    ]);
  }
}

/// Shared "How to Play" dialog used by the session challenges.
Future<void> showHowToPlayDialog(
  BuildContext context, {
  required String title,
  required List<String> steps,
  String? example,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: cardColor(context),
      title: Row(children: [
        const Icon(Icons.sports_esports_rounded, color: C.purple),
        const SizedBox(width: 8),
        Expanded(child: Text(title)),
      ]),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              _howToPlayStep(context, '${i + 1}', steps[i]),
            if (example != null) ...[
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: C.yellow.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.yellow.withValues(alpha: .55)),
                ),
                child: Text(
                  example,
                  style: TextStyle(
                      color: ink(context),
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n(context, 'GOT IT', 'NAINTINDIHAN KO')),
        ),
      ],
    ),
  );
}

Widget _howToPlayStep(BuildContext context, String number, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CircleAvatar(
        radius: 11,
        backgroundColor: C.blue,
        child: Text(number,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(text,
            style: TextStyle(color: ink(context), fontSize: 13, height: 1.35)),
      ),
    ]),
  );
}

class SessionContinueBar extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  const SessionContinueBar({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: BigButton(label,
              icon: Icons.arrow_forward_rounded,
              color: C.orange,
              onTap: enabled ? onTap : null),
        ),
      );
}

class ValueStepper extends StatelessWidget {
  final String label;
  final double value;
  final String unit;
  final double min;
  final double max;
  final double step;
  final bool enabled;
  final ValueChanged<double> onChanged;
  const ValueStepper({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.enabled = true,
  });

  Widget _btn(IconData icon, bool on, VoidCallback cb) {
    return Material(
      color: on ? C.blue : Colors.grey.shade400,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: on ? cb : null,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: subText(context))),
        const SizedBox(height: 6),
        Row(children: [
          _btn(Icons.remove, enabled && value - step >= min - 1e-9,
              () => onChanged(value - step)),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10),
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.blue.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('${fmt(value)} $unit',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
          _btn(Icons.add, enabled && value + step <= max + 1e-9,
              () => onChanged(value + step)),
        ]),
      ]),
    );
  }
}

// ---------------- 2D vehicle illustrations ----------------
enum VehicleType {
  autoRickshaw,
  car,
  bicycle,
  motorcycle,
  bus,
  train,
  airplane
}

void paintAutoRickshaw(Canvas canvas, Rect r, {double spin = 0}) {
  final w = r.width, h = r.height;
  Offset p(double x, double y) => Offset(r.left + w * x, r.top + h * y);
  final green = Paint()..color = const Color(0xFF168A63);
  final deepGreen = Paint()..color = const Color(0xFF0D654B);
  final yellow = Paint()..color = const Color(0xFFFFC94A);
  final shade = Paint()..color = const Color(0xFFE5A92D);
  final glass = Paint()..color = const Color(0xFFBDE7F4);
  final frame = Paint()
    ..color = const Color(0xFF173D35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = h * .055;

  // Passenger cabin and rounded yellow canopy.
  final cabin = Path()
    ..moveTo(p(.08, .43).dx, p(.08, .43).dy)
    ..lineTo(p(.16, .22).dx, p(.16, .22).dy)
    ..quadraticBezierTo(
        p(.20, .11).dx, p(.20, .11).dy, p(.35, .10).dx, p(.35, .10).dy)
    ..lineTo(p(.66, .10).dx, p(.66, .10).dy)
    ..quadraticBezierTo(
        p(.76, .12).dx, p(.76, .12).dy, p(.79, .27).dx, p(.79, .27).dy)
    ..lineTo(p(.84, .47).dx, p(.84, .47).dy)
    ..close();
  canvas.drawPath(cabin, yellow);
  canvas.drawPath(cabin, frame);

  // Glazed passenger windows, divided by the tuk-tuk's canopy supports.
  final windows = Path()
    ..moveTo(p(.22, .38).dx, p(.22, .38).dy)
    ..lineTo(p(.27, .20).dx, p(.27, .20).dy)
    ..lineTo(p(.46, .20).dx, p(.46, .20).dy)
    ..lineTo(p(.46, .38).dx, p(.46, .38).dy)
    ..close()
    ..moveTo(p(.51, .20).dx, p(.51, .20).dy)
    ..lineTo(p(.65, .20).dx, p(.65, .20).dy)
    ..lineTo(p(.72, .38).dx, p(.72, .38).dy)
    ..lineTo(p(.51, .38).dx, p(.51, .38).dy)
    ..close();
  canvas.drawPath(windows, glass);
  canvas.drawPath(windows, frame);
  canvas.drawLine(p(.49, .18), p(.49, .76), frame);

  // Green lower body, front nose, and fenders make the three-wheeler shape clear.
  canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(
              p(.10, .43).dx, p(.10, .43).dy, p(.76, .78).dx, p(.76, .78).dy),
          Radius.circular(h * .10)),
      green);
  final front = Path()
    ..moveTo(p(.70, .47).dx, p(.70, .47).dy)
    ..lineTo(p(.88, .49).dx, p(.88, .49).dy)
    ..lineTo(p(.97, .65).dx, p(.97, .65).dy)
    ..lineTo(p(.93, .75).dx, p(.93, .75).dy)
    ..lineTo(p(.74, .75).dx, p(.74, .75).dy)
    ..close();
  canvas.drawPath(front, green);
  canvas.drawRect(
      Rect.fromLTRB(
          p(.14, .69).dx, p(.14, .69).dy, p(.77, .75).dx, p(.77, .75).dy),
      deepGreen);
  canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(
              p(.78, .52).dx, p(.78, .52).dy, p(.96, .60).dx, p(.96, .60).dy),
          Radius.circular(h * .04)),
      shade);
  canvas.drawCircle(
      p(.955, .64), h * .055, Paint()..color = const Color(0xFFFFF0A8));
  canvas.drawLine(p(.90, .76), p(.99, .76), deepGreen..strokeWidth = h * .07);

  // Small driver silhouette behind the front windshield.
  canvas.drawCircle(
      p(.72, .35), h * .075, Paint()..color = const Color(0xFF754B35));
  canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(
              p(.67, .40).dx, p(.67, .40).dy, p(.77, .57).dx, p(.77, .57).dy),
          Radius.circular(h * .05)),
      deepGreen);

  // A visible rear wheel and front wheel give the classic three-wheel profile.
  _paintWheel(canvas, p(.23, .82), h * .16, spin: spin);
  _paintWheel(canvas, p(.87, .84), h * .14, spin: spin);
}

void _paintWheel(Canvas canvas, Offset c, double radius, {double spin = 0}) {
  canvas.drawCircle(c, radius, Paint()..color = const Color(0xFF1F2733));
  canvas.drawCircle(c, radius * 0.5, Paint()..color = const Color(0xFFC3CCD9));
  final spoke = Paint()
    ..color = const Color(0xFF6B778A)
    ..strokeWidth = radius * 0.14;
  final d = Offset(math.cos(spin), math.sin(spin)) * (radius * 0.62);
  canvas.drawLine(c - d, c + d, spoke);
  final e = Offset(-d.dy, d.dx);
  canvas.drawLine(c - e, c + e, spoke);
}

void paintCar(Canvas canvas, Rect r, Color color, {double spin = 0}) {
  final w = r.width, h = r.height;
  Offset p(double fx, double fy) => Offset(r.left + w * fx, r.top + h * fy);

  final fill = Paint()..color = color;
  final shade = Paint()..color = Color.lerp(color, Colors.black, 0.25)!;
  final glass = Paint()..color = const Color(0xFFCDE9FF);

  canvas.drawPath(
    Path()
      ..addPolygon(
          [p(0.2, 0.45), p(0.32, 0.08), p(0.68, 0.08), p(0.84, 0.45)], true),
    fill,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left, r.top + h * 0.38, w, h * 0.44),
        Radius.circular(h * 0.18)),
    fill,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left, r.top + h * 0.66, w, h * 0.16),
        Radius.circular(h * 0.08)),
    shade,
  );
  canvas.drawPath(
      Path()
        ..addPolygon(
            [p(0.27, 0.4), p(0.36, 0.16), p(0.49, 0.16), p(0.49, 0.4)], true),
      glass);
  canvas.drawPath(
      Path()
        ..addPolygon(
            [p(0.53, 0.4), p(0.53, 0.16), p(0.66, 0.16), p(0.76, 0.4)], true),
      glass);

  for (final fx in [0.25, 0.75]) {
    _paintWheel(canvas, p(fx, 0.82), h * 0.18, spin: spin);
  }
  canvas.drawCircle(
      p(0.965, 0.52), h * 0.05, Paint()..color = const Color(0xFFFFF0A8));
  canvas.drawCircle(
      p(0.03, 0.52), h * 0.04, Paint()..color = const Color(0xFFFF6B5E));
}

void paintBicycle(Canvas canvas, Rect r, {double spin = 0}) {
  final w = r.width, h = r.height;
  Offset p(double fx, double fy) => Offset(r.left + w * fx, r.top + h * fy);

  final frame = Paint()
    ..color = C.teal
    ..strokeWidth = h * 0.06
    ..strokeCap = StrokeCap.round;
  final seat = Paint()..color = const Color(0xFF2F3640);
  final handle = Paint()
    ..color = const Color(0xFF5C6778)
    ..strokeWidth = h * 0.05
    ..strokeCap = StrokeCap.round;

  _paintWheel(canvas, p(0.28, 0.78), h * 0.22, spin: spin);
  _paintWheel(canvas, p(0.72, 0.78), h * 0.22, spin: spin);

  canvas.drawLine(p(0.28, 0.78), p(0.52, 0.38), frame);
  canvas.drawLine(p(0.72, 0.78), p(0.52, 0.38), frame);
  canvas.drawLine(p(0.28, 0.78), p(0.72, 0.78), frame);
  canvas.drawLine(p(0.52, 0.38), p(0.62, 0.22), frame);
  canvas.drawLine(p(0.62, 0.22), p(0.78, 0.28), handle);
  canvas.drawLine(p(0.78, 0.28), p(0.82, 0.18), handle);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: p(0.48, 0.30), width: w * 0.14, height: h * 0.06),
        Radius.circular(h * 0.03)),
    seat,
  );
  canvas.drawCircle(p(0.52, 0.38), h * 0.04, Paint()..color = C.orange);
}

void paintMotorcycle(Canvas canvas, Rect r, {double spin = 0, Color? color}) {
  final w = r.width, h = r.height;
  Offset p(double fx, double fy) => Offset(r.left + w * fx, r.top + h * fy);
  final tire = Paint()..color = const Color(0xFF1B2430);
  final rim = Paint()..color = const Color(0xFFC5D2DE);
  final metal = Paint()
    ..color = const Color(0xFF34485C)
    ..style = PaintingStyle.stroke
    ..strokeWidth = h * .065
    ..strokeCap = StrokeCap.round;
  final frame = Paint()
    ..color = const Color(0xFF596B7C)
    ..strokeWidth = h * .055
    ..strokeCap = StrokeCap.round;

  // Keep both wheels fully visible and give them bright hubs.
  for (final x in [.19, .81]) {
    canvas.drawCircle(p(x, .76), h * .23, tire);
    canvas.drawCircle(p(x, .76), h * .145, rim);
    canvas.drawCircle(p(x, .76), h * .07, Paint()..color = C.blue);
    canvas.drawCircle(p(x, .76), h * .035, tire);
  }

  // Motorcycle chassis and a distinct engine block between the wheels.
  canvas.drawLine(p(.19, .76), p(.49, .48), frame);
  canvas.drawLine(p(.49, .48), p(.70, .75), frame);
  canvas.drawLine(p(.70, .75), p(.19, .76), frame);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTRB(
          p(.42, .55).dx, p(.42, .55).dy, p(.65, .76).dx, p(.65, .76).dy),
      Radius.circular(h * .06),
    ),
    Paint()..color = const Color(0xFF566575),
  );
  canvas.drawLine(
      p(.47, .59),
      p(.60, .70),
      Paint()
        ..color = const Color(0xFFB8C5D1)
        ..strokeWidth = h * .035);

  // Fuel tank and front fairing form the classic raised motorcycle profile.
  final body = Path()
    ..moveTo(p(.34, .48).dx, p(.34, .48).dy)
    ..quadraticBezierTo(
        p(.40, .29).dx, p(.40, .29).dy, p(.57, .34).dx, p(.57, .34).dy)
    ..lineTo(p(.70, .43).dx, p(.70, .43).dy)
    ..lineTo(p(.86, .50).dx, p(.86, .50).dy)
    ..lineTo(p(.78, .61).dx, p(.78, .61).dy)
    ..lineTo(p(.62, .58).dx, p(.62, .58).dy)
    ..lineTo(p(.48, .55).dx, p(.48, .55).dy)
    ..close();
  canvas.drawPath(body, Paint()..color = color ?? C.blue);
  canvas.drawPath(body, metal);

  // Padded seat, handle bars, fork, exhaust, and headlight.
  canvas.drawLine(p(.30, .43), p(.48, .42), metal);
  canvas.drawLine(p(.67, .39), p(.75, .25), metal);
  canvas.drawLine(p(.75, .25), p(.89, .27), metal);
  canvas.drawLine(p(.75, .43), p(.81, .72), metal);
  canvas.drawLine(
      p(.41, .72),
      p(.70, .78),
      Paint()
        ..color = const Color(0xFFD4DEE7)
        ..strokeWidth = h * .07);
  canvas.drawCircle(
      p(.86, .48), h * .055, Paint()..color = const Color(0xFFFFF0A8));
  canvas.drawLine(
      p(.54, .64),
      p(.68, .64),
      Paint()
        ..color = C.orange
        ..strokeWidth = h * .045);
}

void paintBus(Canvas canvas, Rect r, {double spin = 0}) {
  final w = r.width, h = r.height;
  Offset p(double fx, double fy) => Offset(r.left + w * fx, r.top + h * fy);

  final body = Paint()..color = C.yellow;
  final shade = Paint()..color = const Color(0xFFD99A2B);
  final glass = Paint()..color = const Color(0xFFCDE9FF);
  final trim = Paint()..color = const Color(0xFF2F3640);

  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + w * 0.04, r.top + h * 0.18, w * 0.92, h * 0.52),
        Radius.circular(h * 0.08)),
    body,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + w * 0.04, r.top + h * 0.62, w * 0.92, h * 0.12),
        Radius.circular(h * 0.04)),
    shade,
  );
  for (final fx in [0.18, 0.34, 0.50, 0.66, 0.82]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: p(fx, 0.38), width: w * 0.11, height: h * 0.22),
          Radius.circular(h * 0.03)),
      glass,
    );
  }
  trim.strokeWidth = h * 0.04;
  canvas.drawLine(p(0.04, 0.52), p(0.96, 0.52), trim);
  _paintWheel(canvas, p(0.22, 0.82), h * 0.16, spin: spin);
  _paintWheel(canvas, p(0.78, 0.82), h * 0.16, spin: spin);
  canvas.drawCircle(
      p(0.94, 0.48), h * 0.04, Paint()..color = const Color(0xFFFFF0A8));
}

void paintTrain(Canvas canvas, Rect r, {double spin = 0}) {
  final w = r.width, h = r.height;
  Offset p(double fx, double fy) => Offset(r.left + w * fx, r.top + h * fy);

  final body = Paint()..color = C.blue;
  final cab = Paint()..color = const Color(0xFF1565C0);
  final glass = Paint()..color = const Color(0xFFCDE9FF);
  final stack = Paint()..color = const Color(0xFF37474F);
  final stripe = Paint()..color = C.red;

  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromLTWH(r.left + w * 0.08, r.top + h * 0.28, w * 0.84, h * 0.42),
        Radius.circular(h * 0.06)),
    body,
  );
  canvas.drawPath(
    Path()
      ..moveTo(p(0.08, 0.70).dx, p(0.08, 0.70).dy)
      ..lineTo(p(0.22, 0.22).dx, p(0.22, 0.22).dy)
      ..lineTo(p(0.42, 0.28).dx, p(0.42, 0.28).dy)
      ..lineTo(p(0.42, 0.70).dx, p(0.42, 0.70).dy)
      ..close(),
    cab,
  );
  canvas.drawRRect(
    RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: p(0.28, 0.40), width: w * 0.10, height: h * 0.18),
        Radius.circular(h * 0.02)),
    glass,
  );
  canvas.drawRect(
      Rect.fromCenter(center: p(0.18, 0.18), width: w * 0.06, height: h * 0.16),
      stack);
  canvas.drawRect(
      Rect.fromLTWH(r.left + w * 0.46, r.top + h * 0.48, w * 0.40, h * 0.06),
      stripe);
  for (final fx in [0.58, 0.72, 0.86]) {
    _paintWheel(canvas, p(fx, 0.84), h * 0.10, spin: spin);
  }
}

void paintAirplane(Canvas canvas, Rect r, {double spin = 0}) {
  final w = r.width;
  final h = r.height;
  Offset p(double x, double y) => Offset(r.left + w * x, r.top + h * y);
  final body = Paint()..color = const Color(0xFFF4F8FC);
  final wing = Paint()..color = const Color(0xFF9CB5CC);
  final accent = Paint()..color = C.blue;
  final window = Paint()..color = const Color(0xFF2874B8);
  final outline = Paint()
    ..color = const Color(0xFF38546D)
    ..style = PaintingStyle.stroke
    ..strokeWidth = h * .035;

  // Side-on passenger plane with the cockpit and nose pointing right.
  final fuselage = Path()
    ..moveTo(p(.06, .49).dx, p(.06, .49).dy)
    ..quadraticBezierTo(
        p(.12, .39).dx, p(.12, .39).dy, p(.25, .39).dx, p(.25, .39).dy)
    ..lineTo(p(.82, .39).dx, p(.82, .39).dy)
    ..quadraticBezierTo(
        p(.91, .39).dx, p(.91, .39).dy, p(.98, .50).dx, p(.98, .50).dy)
    ..quadraticBezierTo(
        p(.91, .61).dx, p(.91, .61).dy, p(.82, .61).dx, p(.82, .61).dy)
    ..lineTo(p(.25, .61).dx, p(.25, .61).dy)
    ..quadraticBezierTo(
        p(.12, .61).dx, p(.12, .61).dy, p(.06, .51).dx, p(.06, .51).dy)
    ..close();
  canvas.drawPath(fuselage, body);
  canvas.drawPath(fuselage, outline);

  final tail = Path()
    ..moveTo(p(.18, .42).dx, p(.18, .42).dy)
    ..lineTo(p(.04, .15).dx, p(.04, .15).dy)
    ..lineTo(p(.25, .39).dx, p(.25, .39).dy)
    ..lineTo(p(.25, .61).dx, p(.25, .61).dy)
    ..lineTo(p(.04, .84).dx, p(.04, .84).dy)
    ..lineTo(p(.18, .58).dx, p(.18, .58).dy)
    ..close();
  canvas.drawPath(tail, wing);
  canvas.drawPath(tail, outline);

  final nearWing = Path()
    ..moveTo(p(.44, .55).dx, p(.44, .55).dy)
    ..lineTo(p(.63, .96).dx, p(.63, .96).dy)
    ..lineTo(p(.79, .96).dx, p(.79, .96).dy)
    ..lineTo(p(.68, .56).dx, p(.68, .56).dy)
    ..close();
  canvas.drawPath(nearWing, wing);
  canvas.drawPath(nearWing, outline);
  canvas.drawLine(
      p(.25, .58),
      p(.78, .58),
      Paint()
        ..color = C.red
        ..strokeWidth = h * .045);
  canvas.drawPath(
      Path()
        ..moveTo(p(.83, .40).dx, p(.83, .40).dy)
        ..lineTo(p(.92, .44).dx, p(.92, .44).dy)
        ..lineTo(p(.95, .50).dx, p(.95, .50).dy)
        ..lineTo(p(.83, .50).dx, p(.83, .50).dy)
        ..close(),
      window);
  for (var x = .32; x <= .76; x += .09) {
    canvas.drawCircle(p(x, .46), h * .035, window);
  }
  // Engine under the wing, plus landing wheels to reinforce its airplane shape.
  canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(
              p(.55, .70).dx, p(.55, .70).dy, p(.67, .84).dx, p(.67, .84).dy),
          Radius.circular(h * .06)),
      body);
  canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTRB(
              p(.55, .70).dx, p(.55, .70).dy, p(.67, .84).dx, p(.67, .84).dy),
          Radius.circular(h * .06)),
      outline);
  canvas.drawCircle(p(.47, .67), h * .045, outline..style = PaintingStyle.fill);
  canvas.drawCircle(p(.72, .67), h * .045, outline..style = PaintingStyle.fill);
  canvas.drawRect(
      Rect.fromLTRB(
          p(.27, .53).dx, p(.27, .53).dy, p(.79, .59).dx, p(.79, .59).dy),
      accent);
}

void paintVehicle(Canvas canvas, Rect r, VehicleType type,
    {double spin = 0, Color? color}) {
  switch (type) {
    case VehicleType.autoRickshaw:
      paintAutoRickshaw(canvas, r, spin: spin);
    case VehicleType.car:
      paintCar(canvas, r, color ?? C.red, spin: spin);
    case VehicleType.bicycle:
      paintBicycle(canvas, r, spin: spin);
    case VehicleType.motorcycle:
      paintMotorcycle(canvas, r, spin: spin, color: color);
    case VehicleType.bus:
      paintBus(canvas, r, spin: spin);
    case VehicleType.train:
      paintTrain(canvas, r, spin: spin);
    case VehicleType.airplane:
      paintAirplane(canvas, r, spin: spin);
  }
}

class VehicleWidget extends StatelessWidget {
  final VehicleType type;
  final double width;
  final double spin;
  final Color? color;

  const VehicleWidget({
    super.key,
    required this.type,
    this.width = 64,
    this.spin = 0,
    this.color,
  });

  double get _aspectRatio {
    switch (type) {
      case VehicleType.autoRickshaw:
        return 0.74;
      case VehicleType.bicycle:
        return 1;
      case VehicleType.bus:
        return 0.36;
      case VehicleType.train:
        return 0.44;
      case VehicleType.airplane:
        return 0.34;
      case VehicleType.motorcycle:
        return 1;
      default:
        return 0.42;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (type == VehicleType.autoRickshaw) {
      return RickshawIllustration(width: width);
    }
    if (type == VehicleType.bicycle) {
      return Image.asset(
        'assets/vehicles/bicycle.png',
        width: width,
        height: width,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
    }
    if (type == VehicleType.motorcycle) {
      return Image.asset(
        'assets/vehicles/motorcycle.png',
        width: width,
        height: width,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      );
    }
    return CustomPaint(
      size: Size(width, width * _aspectRatio),
      painter: _VehiclePainter(type: type, spin: spin, color: color),
    );
  }
}

class RickshawIllustration extends StatelessWidget {
  final double width;

  const RickshawIllustration({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    final height = width * .74;
    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: Image.asset(
            'assets/vehicles/auto_rickshaw.png',
            width: width,
            height: width,
          ),
        ),
      ),
    );
  }
}

class _VehiclePainter extends CustomPainter {
  final VehicleType type;
  final double spin;
  final Color? color;

  _VehiclePainter({required this.type, required this.spin, this.color});

  @override
  void paint(Canvas canvas, Size size) =>
      paintVehicle(canvas, Offset.zero & size, type, spin: spin, color: color);

  @override
  bool shouldRepaint(_VehiclePainter old) =>
      old.type != type || old.spin != spin || old.color != color;
}

class CarWidget extends StatelessWidget {
  final double width;
  final Color color;
  const CarWidget({super.key, this.width = 120, this.color = C.red});

  @override
  Widget build(BuildContext context) {
    return VehicleWidget(type: VehicleType.car, width: width, color: color);
  }
}

/// Cartoon roadside scene shared by the road-race challenges.
/// It paints the sky, sun, clouds, hills, trees, the road and a finish flag,
/// then places the star stops and the car along the road.
class RoadRaceScene extends StatelessWidget {
  final int progress;
  final int stops;

  const RoadRaceScene({super.key, required this.progress, this.stops = 9});

  @override
  Widget build(BuildContext context) {
    final dark = isDark(context);
    return LayoutBuilder(builder: (context, constraints) {
      final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 88.0;
      final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 320.0;
      final roadTop = h * .58;
      final roadBot = h * .80;
      final roadMid = (roadTop + roadBot) / 2;
      final star = math
          .min(math.min(h * .135, w * .06), 48.0)
          .clamp(18.0, 48.0)
          .toDouble();
      final carW = math
          .min(math.min(h * .30, w * .18), 96.0)
          .clamp(44.0, 96.0)
          .toDouble();
      final carH = carW * .42;
      // Star stops run from 22% to 80% of the lane; the car waits at the
      // start line (7.5%) until the first correct answer.
      double centerFrac(int i) => i <= 0 ? .075 : .22 + (i - 1) * .0725;

      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: dark ? const Color(0xFF3A4A6B) : const Color(0xFF7CC5E8),
              width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.5),
          child: Stack(children: [
            Positioned.fill(
              child: CustomPaint(painter: _RoadRaceScenePainter(dark: dark)),
            ),
            for (var i = 1; i <= stops; i++)
              Positioned(
                left: centerFrac(i) * w - star / 2,
                top: roadMid - star / 2,
                width: star,
                height: star,
                child: _starStop(star, i <= progress),
              ),
            Positioned(
              right: w * .008,
              top: roadTop - star * .35,
              width: star * 1.7,
              height: roadBot - roadTop + star * .35,
              child: const CustomPaint(painter: _RaceFlagPainter()),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              left: centerFrac(progress) * w - carW / 2,
              top: roadMid - carH / 2,
              width: carW,
              height: carH,
              child: VehicleWidget(
                type: VehicleType.car,
                width: carW,
                color: C.red,
              ),
            ),
          ]),
        ),
      );
    });
  }

  Widget _starStop(double size, bool done) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? C.yellow : Colors.white,
          border: Border.all(
              color: done ? const Color(0xFFE9A912) : const Color(0xFFB9C6D6),
              width: size * .075),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: .12),
                blurRadius: 3,
                offset: const Offset(0, 1)),
          ],
        ),
        child: Icon(
          Icons.star_rounded,
          size: size * .6,
          color: done ? Colors.white : const Color(0xFFB9C6D6),
        ),
      );
}

class _RoadRaceScenePainter extends CustomPainter {
  _RoadRaceScenePainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final roadTop = h * .58;
    final roadBot = h * .80;

    // sky
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF0B1B36), Color(0xFF1B4A70)]
              : const [Color(0xFF8ED8FF), Color(0xFFE2F7FF)],
        ).createShader(Offset.zero & size),
    );

    // sun / moon
    final sun = Offset(w * .87, h * .16);
    if (dark) {
      canvas.drawCircle(sun, h * .05, Paint()..color = const Color(0xFFEAF2FF));
    } else {
      canvas.drawCircle(sun, h * .105,
          Paint()..color = const Color(0xFFFFE66D).withValues(alpha: .28));
      canvas.drawCircle(sun, h * .07,
          Paint()..color = const Color(0xFFFFDE59).withValues(alpha: .55));
      canvas.drawCircle(sun, h * .05, Paint()..color = const Color(0xFFFFD93D));
    }

    // clouds
    final cloudAlpha = dark ? .10 : .9;
    _cloudShape(canvas, Offset(w * .14, h * .22), h * .05,
        Colors.white.withValues(alpha: cloudAlpha));
    _cloudShape(canvas, Offset(w * .37, h * .39), h * .036,
        Colors.white.withValues(alpha: cloudAlpha * .9));
    _cloudShape(canvas, Offset(w * .66, h * .13), h * .042,
        Colors.white.withValues(alpha: cloudAlpha * .95));

    // far hills
    final far = Paint()
      ..color = dark ? const Color(0xFF1B3F37) : const Color(0xFF9FE3B4);
    canvas.drawOval(
        Rect.fromLTRB(-w * .3, roadTop - h * .22, w * .55, roadTop + h * .10),
        far);
    canvas.drawOval(
        Rect.fromLTRB(w * .42, roadTop - h * .26, w * 1.35, roadTop + h * .10),
        far);

    // trees behind the road
    _treeShape(canvas, Offset(w * .05, roadTop + 1), h * .17, dark: dark);
    _pineShape(canvas, Offset(w * .95, roadTop), h * .16, dark: dark);
    _treeShape(canvas, Offset(w * .28, roadTop - h * .10), h * .10, dark: dark);
    _treeShape(canvas, Offset(w * .73, roadTop - h * .13), h * .09, dark: dark);

    // grass ground
    final grassRect = Rect.fromLTWH(0, roadTop + 2, w, h - roadTop - 2);
    canvas.drawRect(
      grassRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF1D4A34), Color(0xFF143527)]
              : const [Color(0xFF8BDF7B), Color(0xFF59C459)],
        ).createShader(grassRect),
    );

    // road
    final roadRect = Rect.fromLTWH(0, roadTop, w, roadBot - roadTop);
    canvas.drawRect(
        roadRect,
        Paint()
          ..color = dark ? const Color(0xFF2A3342) : const Color(0xFF5B6472));
    canvas.drawRect(
      Rect.fromLTWH(0, roadTop, w, (roadBot - roadTop) * .20),
      Paint()..color = dark ? const Color(0xFF232B38) : const Color(0xFF4E5765),
    );
    final whiteLine = Colors.white.withValues(alpha: dark ? .45 : .9);
    canvas.drawRect(
        Rect.fromLTWH(0, roadTop + 5, w, 2), Paint()..color = whiteLine);
    canvas.drawRect(
        Rect.fromLTWH(0, roadBot - 7, w, 2), Paint()..color = whiteLine);
    final dashPaint = Paint()
      ..color = Colors.white.withValues(alpha: dark ? .35 : .8);
    final dashW = (w * .03).clamp(10.0, 18.0);
    for (var x = 4.0; x < w - 4; x += dashW * 1.9) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(x, (roadTop + roadBot) / 2 - 1.7, dashW, 3.4),
            const Radius.circular(2)),
        dashPaint,
      );
    }

    // foreground grass details
    _bushShape(canvas, Offset(w * .08, h * .92), h * .05, dark: dark);
    _bushShape(canvas, Offset(w * .33, h * .96), h * .038, dark: dark);
    _bushShape(canvas, Offset(w * .86, h * .93), h * .045, dark: dark);
    if (!dark) {
      _flowerShape(canvas, Offset(w * .20, h * .90), h * .022);
      _flowerShape(canvas, Offset(w * .63, h * .95), h * .018);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadRaceScenePainter old) => old.dark != dark;
}

class _RaceFlagPainter extends CustomPainter {
  const _RaceFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final poleX = w * .16;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(poleX - 1.5, h * .05, 3, h * .92),
          const Radius.circular(2)),
      Paint()..color = const Color(0xFF4B5563),
    );
    final rect = Rect.fromLTWH(poleX + 1.5, h * .08, w * .78, h * .44);
    const cols = 4;
    const rows = 3;
    final cw = rect.width / cols;
    final ch = rect.height / rows;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        canvas.drawRect(
          Rect.fromLTWH(
              rect.left + c * cw, rect.top + r * ch, cw + .5, ch + .5),
          Paint()
            ..color = (r + c).isEven ? Colors.white : const Color(0xFF1F2937),
        );
      }
    }
    canvas.drawRect(
      rect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFF374151).withValues(alpha: .5),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _cloudShape(Canvas canvas, Offset c, double r, Color color) {
  final paint = Paint()..color = color;
  canvas.drawCircle(Offset(c.dx - r * 1.15, c.dy + r * .12), r * .7, paint);
  canvas.drawCircle(Offset(c.dx, c.dy - r * .35), r, paint);
  canvas.drawCircle(Offset(c.dx + r * 1.1, c.dy + r * .05), r * .78, paint);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(c.dx, c.dy + r * .35),
          width: r * 3.6,
          height: r * 1.05),
      Radius.circular(r * .55),
    ),
    paint,
  );
}

void _treeShape(Canvas canvas, Offset base, double s, {required bool dark}) {
  final trunk = Paint()
    ..color = dark ? const Color(0xFF5A4026) : const Color(0xFF8A5A2B);
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(
          center: Offset(base.dx, base.dy - s * .28),
          width: s * .17,
          height: s * .6),
      Radius.circular(s * .06),
    ),
    trunk,
  );
  final darkLeaf = Paint()
    ..color = dark ? const Color(0xFF245F3A) : const Color(0xFF3FA34D);
  final lightLeaf = Paint()
    ..color = dark ? const Color(0xFF2E7A48) : const Color(0xFF5CC55E);
  canvas.drawCircle(
      Offset(base.dx - s * .20, base.dy - s * .62), s * .30, darkLeaf);
  canvas.drawCircle(
      Offset(base.dx + s * .22, base.dy - s * .66), s * .28, lightLeaf);
  canvas.drawCircle(Offset(base.dx, base.dy - s * .90), s * .33, lightLeaf);
  canvas.drawCircle(
      Offset(base.dx - s * .02, base.dy - s * .74), s * .30, darkLeaf);
}

void _pineShape(Canvas canvas, Offset base, double s, {required bool dark}) {
  final trunk = Paint()
    ..color = dark ? const Color(0xFF4A3520) : const Color(0xFF7A4E26);
  canvas.drawRect(
      Rect.fromLTWH(base.dx - s * .045, base.dy - s * .22, s * .09, s * .24),
      trunk);
  final leaf = Paint()
    ..color = dark ? const Color(0xFF2A6B42) : const Color(0xFF2F9E55);
  for (var i = 0; i < 3; i++) {
    final topY = base.dy - s * (0.95 - i * 0.24);
    final bottomY = base.dy - s * (0.42 - i * 0.20);
    final half = s * (0.20 + i * 0.10);
    final path = Path()
      ..moveTo(base.dx, topY)
      ..lineTo(base.dx - half, bottomY)
      ..lineTo(base.dx + half, bottomY)
      ..close();
    canvas.drawPath(path, leaf);
  }
}

void _bushShape(Canvas canvas, Offset c, double r, {required bool dark}) {
  final paint = Paint()
    ..color = dark ? const Color(0xFF245E3D) : const Color(0xFF46B25A);
  canvas.drawCircle(Offset(c.dx - r, c.dy), r * .8, paint);
  canvas.drawCircle(Offset(c.dx + r * .9, c.dy), r * .7, paint);
  canvas.drawCircle(c, r, paint);
}

void _flowerShape(Canvas canvas, Offset c, double r) {
  final stem = Paint()
    ..color = const Color(0xFF3E9B48)
    ..strokeWidth = r * .35
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(c, Offset(c.dx, c.dy + r * 1.8), stem);
  final petal = Paint()..color = const Color(0xFFFF7FA8);
  for (var i = 0; i < 5; i++) {
    final a = i * math.pi * 2 / 5;
    canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r * .55, c.dy + math.sin(a) * r * .55),
        r * .5,
        petal);
  }
  canvas.drawCircle(c, r * .42, Paint()..color = const Color(0xFFFFD93D));
}
