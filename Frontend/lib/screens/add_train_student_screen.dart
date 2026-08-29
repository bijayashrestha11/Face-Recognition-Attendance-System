import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_constants.dart';
import '../services/api_service.dart';
import '../widgets/app_bar.dart';
import '../widgets/curved_header.dart';

class AddTrainStudentScreen extends StatefulWidget {
  const AddTrainStudentScreen({super.key});
  static const routeName = '/addtrainstudent';

  @override
  State<AddTrainStudentScreen> createState() => _AddTrainStudentScreenState();
}

class _AddTrainStudentScreenState extends State<AddTrainStudentScreen> {
  late TextEditingController textController1;
  late TextEditingController textController2;

  final ImagePicker _picker = ImagePicker();
  Map<String, dynamic> faceImages = {};
  List<String> detectedImages = [];

  @override
  void initState() {
    super.initState();
    textController1 = TextEditingController();
    textController2 = TextEditingController();
  }

  @override
  void dispose() {
    textController1.dispose();
    textController2.dispose();
    super.dispose();
  }

  void _pickImages() async {
    final images = await _picker.pickMultiImage();
    if (images.isEmpty) return;

    List<String> imagePaths = images.map((img) => img.path).toList();

    try {
      Map<String, dynamic> detected = await ApiService.checkFaces(imagePaths);
      faceImages = {...faceImages, ...detected};
      detectedImages = faceImages.keys.toList();
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error detecting faces: $err')),
        );
      }
    }
    if (mounted) setState(() {});
  }

  void _onUpload(String label) async {
    if (detectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No images to upload')),
      );
      return;
    }
    try {
      await ApiService.uploadTrainingImages(detectedImages, label);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Images uploaded successfully')),
        );
      }
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $err')),
        );
      }
    }
  }

  void _onTrain() async {
    try {
      await ApiService.startTraining();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Training started successfully')),
        );
      }
    } catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Training failed: $err')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SmartAttendanceAppBar(
        showLogout: true,
        showBackButton: true,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(1, 0, 0, 0),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CurvedHeader(),
                // Class input
                Align(
                  alignment: const AlignmentDirectional(0, 0),
                  child: Padding(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(35, 0, 35, 0),
                    child: TextFormField(
                      onChanged: (_) => EasyDebounce.debounce(
                        'textController1',
                        const Duration(milliseconds: 2000),
                        () => setState(() {}),
                      ),
                      controller: textController1,
                      obscureText: false,
                      decoration: InputDecoration(
                        hintText: 'Class',
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: colorPrimaryLight,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: colorPrimaryLight,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: colorPrimary,
                        ),
                        suffixIcon: textController1.text.isNotEmpty
                            ? InkWell(
                                onTap: () =>
                                    setState(() => textController1.clear()),
                                child: const Icon(
                                  Icons.clear,
                                  color: colorPrimary,
                                  size: 22,
                                ),
                              )
                            : null,
                      ),
                      style: GoogleFonts.getFont(
                        'Roboto',
                        color: colorPrimaryMuted,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.name,
                    ),
                  ),
                ),
                // Roll No input
                Align(
                  alignment: const AlignmentDirectional(0, 0),
                  child: Padding(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(35, 10, 35, 20),
                    child: TextFormField(
                      onChanged: (_) => EasyDebounce.debounce(
                        'textController2',
                        const Duration(milliseconds: 2000),
                        () => setState(() {}),
                      ),
                      controller: textController2,
                      obscureText: false,
                      decoration: InputDecoration(
                        hintText: 'Roll No',
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: colorPrimaryLight,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: colorPrimaryLight,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: colorPrimary,
                        ),
                        suffixIcon: textController2.text.isNotEmpty
                            ? InkWell(
                                onTap: () =>
                                    setState(() => textController2.clear()),
                                child: const Icon(
                                  Icons.clear,
                                  color: colorPrimary,
                                  size: 22,
                                ),
                              )
                            : null,
                      ),
                      style: GoogleFonts.getFont(
                        'Roboto',
                        color: colorPrimaryMuted,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.name,
                    ),
                  ),
                ),
                // Image grid
                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 0),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      physics: const ScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: detectedImages.length + 1,
                      itemBuilder: (BuildContext context, int index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: index == detectedImages.length
                              ? _AddImageButton(onPress: _pickImages)
                              : Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.network(
                                      '$backendUrl/face/${faceImages[detectedImages[index]]}',
                                      fit: BoxFit.cover,
                                    ),
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: Container(
                                        color: const Color.fromRGBO(
                                            255, 255, 244, 0.7),
                                        height: 25,
                                        width: 25,
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          onPressed: () {
                                            faceImages.removeWhere(
                                              (key, value) =>
                                                  key ==
                                                  detectedImages[index],
                                            );
                                            detectedImages =
                                                faceImages.keys.toList();
                                            setState(() {});
                                          },
                                          iconSize: 18.0,
                                          icon: const Icon(Icons.delete),
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      },
                    ),
                  ),
                ),
                // Upload and Train buttons
                Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          0, 20, 0, 20),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(150, 50),
                          backgroundColor: colorSecondary,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                        onPressed: () => _onUpload(textController2.text),
                        child: const Text(
                          'Upload',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          0, 20, 0, 20),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(150, 50),
                          backgroundColor: colorSecondary,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30.0),
                          ),
                        ),
                        onPressed: _onTrain,
                        child: const Text(
                          'Train',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddImageButton extends StatelessWidget {
  final VoidCallback onPress;

  const _AddImageButton({required this.onPress});

  @override
  Widget build(BuildContext context) {
    return Ink(
      color: colorPrimary,
      child: IconButton(
        hoverColor: Colors.transparent,
        icon: const Icon(
          Icons.add_circle,
          color: colorSecondary,
          size: 60,
        ),
        onPressed: onPress,
      ),
    );
  }
}
