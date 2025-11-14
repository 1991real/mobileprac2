import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

void main() => runApp(const GestureApp());

class GestureApp extends StatelessWidget {
  const GestureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GestureHome(),
    );
  }
}

class GestureHome extends StatefulWidget {
  @override
  State<GestureHome> createState() => _GestureHomeState();
}

class _GestureHomeState extends State<GestureHome> {
  String lastGesture = "Ожидание жеста...";
  int gestureCount = 0;
  List<String> history = [];
  Color backgroundColor = Colors.white;

  double _scaleStart = 1.0;

  void registerGesture(String gesture, {Color? color}) {
    setState(() {
      lastGesture = gesture;
      gestureCount++;

      history.insert(0, gesture);
      if (history.length > 5) history.removeLast();

      if (color != null) {
        backgroundColor = color;
      }
    });
  }

  // Свайпы
  void detectVerticalSwipe(DragEndDetails details) {
    const v = 300;
    if (details.primaryVelocity == null) return;

    if (details.primaryVelocity! < -v) {
      registerGesture("Свайп вверх", color: Colors.green[100]);
    } else if (details.primaryVelocity! > v) {
      registerGesture("Свайп вниз", color: Colors.blue[100]);
    }
  }

  void detectHorizontalSwipe(DragEndDetails details) {
    const v = 300;
    if (details.primaryVelocity == null) return;

    if (details.primaryVelocity! < -v) {
      registerGesture("Свайп влево", color: Colors.red[100]);
    } else if (details.primaryVelocity! > v) {
      registerGesture("Свайп вправо", color: Colors.orange[100]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // -------------------
            //   СЧЁТЧИК ЖЕСТОВ
            // -------------------
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "Счётчик жестов: $gestureCount",
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            // -------------------
            //    ОСНОВНАЯ ЗОНА
            // -------------------
            Expanded(
              child: RawGestureDetector(
                gestures: {
                  // Горизонтальный свайп
                  HorizontalDragGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                          HorizontalDragGestureRecognizer>(
                    () => HorizontalDragGestureRecognizer(),
                    (instance) {
                      instance.onEnd = detectHorizontalSwipe;
                    },
                  ),

                  // Вертикальный свайп
                  VerticalDragGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                          VerticalDragGestureRecognizer>(
                    () => VerticalDragGestureRecognizer(),
                    (instance) {
                      instance.onEnd = detectVerticalSwipe;
                    },
                  ),

                  // Масштабирование
                   ScaleGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                          ScaleGestureRecognizer>(
                    () => ScaleGestureRecognizer(),
                    (instance) {
                      instance.onStart = (details) {
                        _scaleStart = 1.0;
                      };
                      instance.onUpdate = (details) {
                        double scale = details.scale;
                        if (scale > _scaleStart + 0.15) {
                          registerGesture("Увеличение");
                          _scaleStart = scale;
                        } else if (scale < _scaleStart - 0.15) {
                          registerGesture("Уменьшение");
                          _scaleStart = scale;
                        }
                      };
                    },
                  ),
                  // Tap
                  TapGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    () => TapGestureRecognizer(),
                    (instance) {
                      instance.onTap = () =>
                          registerGesture("Обнаружен тап");
                    },
                  ),

                  // Long press
                  LongPressGestureRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                          LongPressGestureRecognizer>(
                    () => LongPressGestureRecognizer(),
                    (instance) {
                      instance.onLongPress = () =>
                          registerGesture("Долгое нажатие обнаружено");
                    },
                  ),
                },

                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    child: Text(lastGesture),
                  ),
                ),
              ),
            ),

            // -------------------
            //  ИСТОРИЯ ЖЕСТОВ
            // -------------------
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.black12,
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "История жестов:",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  for (var g in history)
                    Text("• $g", style: const TextStyle(fontSize: 16))
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
