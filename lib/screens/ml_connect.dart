import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// for images
import 'package:image/image.dart' as img;

// for model
import 'package:tflite_flutter/tflite_flutter.dart';


class MLConnectScreen extends StatefulWidget {
  const MLConnectScreen({super.key});

  @override
  State<MLConnectScreen> createState() => _MLConnectScreenState();
}

class _MLConnectScreenState extends State<MLConnectScreen> {
  Widget text = Text('Let AI determine the condition score');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Connect'),
      ),
      body: Center(
        child: TextButton(
          onPressed: () async {
            setState(() {
              text = Text('Loading ......');
            });
            await runModel(
              [
                'assets/test_data/sample2_front.jpg',
                'assets/test_data/sample2_back.jpg'
              ]
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 20
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green, Colors.greenAccent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter
            ),
            borderRadius: BorderRadius.all(Radius.circular(5))
          ),
            child: text
          ),
        ),
      ),
    );
  }

  int IMG_HEIGHT = 360;
  int IMG_WIDTH = 640;

  // resize and normalize the image
  Future<List<List<List<List<double>>>>> preprocessImage(String imagePath) async {
    // load image bytes from Flutter assets
      final ByteData data = await rootBundle.load(imagePath);
      final Uint8List imageBytes = data.buffer.asUint8List();

      // decode image
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception("Failed to load image from $imagePath");
      }

    // resize the image
    img.Image resizedImage = img.copyResize(image, width: IMG_WIDTH, height: IMG_HEIGHT);

    // convert image to normalized 3D List [height, width, channels]
    List<List<List<double>>> imageMatrix = List.generate(
      IMG_HEIGHT,
      (y) => List.generate(
        IMG_WIDTH,
        (x){
          img.Pixel pixel = resizedImage.getPixel(x, y);
          return [
            pixel.r / 255.0,
            pixel.g / 255.0,
            pixel.b / 255.0,
          ];
        }
      )
    );

    return [imageMatrix];
  }

  // forward pass / make prediction
  Future<void> runModel(List<String> imagePaths) async {
    // load the TFLite model
    final interpreter = await Interpreter.fromAsset('assets/test_data/model.tflite');
    interpreter.allocateTensors();

    var inputShape = interpreter.getInputTensor(0).shape;
    print("Model expects input shape: $inputShape");

    // preprocess the images
    List<List<List<List<List<double>>>>> preprocessedImages = [];
    preprocessedImages.add(await preprocessImage(imagePaths[0]));
    preprocessedImages.add(await preprocessImage(imagePaths[1]));

    // prepare output buffer
    var output = {0: List.filled(1 * 5, 0).reshape([1, 5])};

    // forward pass
    interpreter.runForMultipleInputs(preprocessedImages, output);

    print("Model output: $output");

    // get argmax
    List<double> output_probs = output[0]![0];
    int index = 1 + output_probs.indexOf(
      output_probs.reduce(
        (a, b) => a>b ? a : b
      )
    );

    // display the index
    setState(() {
      text = Text('Condition score: $index');
    });
  }
}