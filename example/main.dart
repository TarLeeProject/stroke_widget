import 'package:flutter/material.dart';
import 'package:stroke_widget/stroke_widget.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: Scaffold(
        body: Center(
          child: Container(
            color: Colors.purple.shade300,
            child: StrokeWrapperWidget(
              colors: [Colors.blue, Colors.green, Colors.cyan],
              thickness: 20,
              child: Stack(
                clipBehavior: .none,
                children: [
                  Container(
                    width: 400,
                    height: 360,
                    margin: const EdgeInsets.all(170),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Positioned(
                    left: 100,
                    top: 180,
                    child: Container(
                      height: 230,
                      width: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.amber,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 90,
                    bottom: 120,
                    child: Container(
                      height: 200,
                      width: 230,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: Colors.amber,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Text(
                        "Hello World",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 100,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
