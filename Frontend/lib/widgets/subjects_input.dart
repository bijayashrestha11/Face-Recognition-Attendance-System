import 'package:flutter/material.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';

class SubjectsInput extends StatefulWidget {
  final Function(List<TextEditingController>) callbackfn;

  const SubjectsInput({super.key, required this.callbackfn});

  @override
  State<SubjectsInput> createState() => _SubjectsInputState();
}

class _SubjectsInputState extends State<SubjectsInput> {
  final List<List<TextEditingController>> _controllers = [];
  final List<Widget> _fields = [];

  @override
  void initState() {
    super.initState();
    _addField();
  }

  @override
  void dispose() {
    for (final pair in _controllers) {
      pair[0].dispose();
      pair[1].dispose();
    }
    super.dispose();
  }

  void _addField() {
    final controller = TextEditingController();
    final controller2 = TextEditingController();
    final field = _buildFieldPair(controller, controller2);
    _controllers.add([controller, controller2]);
    _fields.add(field);
    widget.callbackfn([controller, controller2]);
  }

  Widget _buildFieldPair(
    TextEditingController controller,
    TextEditingController controller2,
  ) {
    final fieldIndex = _fields.length;
    return Column(
      children: [
        Align(
          alignment: const AlignmentDirectional(0, 0),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(35, 35, 35, 0),
            child: TextFormField(
              onChanged: (text) => EasyDebounce.debounce(
                'subjectController$fieldIndex',
                const Duration(milliseconds: 2000),
                () {},
              ),
              controller: controller,
              obscureText: false,
              decoration: InputDecoration(
                hintText: 'Subject${fieldIndex + 1}',
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: colorPrimaryLight,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: colorPrimaryLight,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                prefixIcon: const Icon(Icons.subject, color: colorPrimary),
              ),
              style: GoogleFonts.getFont(
                'Roboto',
                color: colorPrimaryMuted,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
              keyboardType: TextInputType.name,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Subject required';
                return null;
              },
            ),
          ),
        ),
        Align(
          alignment: const AlignmentDirectional(0, 0),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(35, 25, 35, 0),
            child: TextFormField(
              onChanged: (_) => EasyDebounce.debounce(
                'classController$fieldIndex',
                const Duration(milliseconds: 2000),
                () => setState(() {}),
              ),
              controller: controller2,
              obscureText: false,
              decoration: InputDecoration(
                hintText: 'Classes for Subject${fieldIndex + 1}',
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: colorPrimaryLight,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: colorPrimaryLight,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(25),
                ),
                prefixIcon: const Icon(
                  Icons.person_outline_rounded,
                  color: colorPrimary,
                ),
              ),
              style: GoogleFonts.getFont(
                'Roboto',
                color: colorPrimaryMuted,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
              keyboardType: TextInputType.multiline,
              validator: (val) {
                if (val == null || val.isEmpty) return 'Classes required';
                return null;
              },
            ),
          ),
        ),
        const Text(
          'Note: Add classes separated by comma',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Color(0xAFEA734D),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ..._fields,
        Align(
          alignment: const AlignmentDirectional(-0.75, 0),
          child: IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: colorSecondary,
              size: 30,
            ),
            iconSize: 10,
            color: Colors.white,
            onPressed: () {
              setState(() {
                _addField();
              });
            },
          ),
        ),
      ],
    );
  }
}
