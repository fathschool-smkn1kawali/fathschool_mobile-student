import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:fath_school/core/components/custom_date_picker.dart';
import 'package:fath_school/core/components/custom_time_picker.dart';
import 'package:fath_school/core/components/custom_text_field.dart';
import 'package:fath_school/core/constants/variables.dart';
import 'package:fath_school/presentation/home/bloc/add_journal/add_journal_bloc.dart';
import 'package:fath_school/presentation/home/bloc/get_lesson/get_lesson_bloc.dart';
import 'package:fath_school/presentation/home/pages/main_page.dart';
import 'package:fath_school/core/core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({Key? key}) : super(key: key);

  @override
  _JournalPageState createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  String? imagePath;
  late final TextEditingController dateController;
  late final TextEditingController timeController;
  late final TextEditingController descriptionController;
  String? _selectedClassName;
  int? _selectedRating;

  @override
  void initState() {
    dateController = TextEditingController();
    timeController = TextEditingController();
    descriptionController = TextEditingController();
    context.read<GetLessonBloc>().add(const GetLessonEvent.getLesson());
    super.initState();
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    setState(() {
      if (pickedFile != null) {
        imagePath = pickedFile.path;
        _saveImagePath(imagePath!);
      } else {
        debugPrint('No file selected.');
      }
    });
  }

  Future<void> _saveImagePath(String imagePath) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('image_path', imagePath);
  }

  Future<void> _clearImagePath() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('image_path');
  }

  String formatDate(DateTime date) {
    final dateFormatter = DateFormat('yyyy-MM-dd');
    return dateFormatter.format(date);
  }

  String formatTime(TimeOfDay time) {
    final formattedTime =
        '${time.hour}:${time.minute.toString().padLeft(2, '0')}:00';
    return formattedTime;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/bg_color.png"),
              fit: BoxFit.fill,
            ),
          ),
        ),
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: const Text("Ulasan"),
          ),
          backgroundColor: Colors.transparent,
          body: ListView(
            padding: const EdgeInsets.all(18.0),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12.0),
                child: Text(
                  'Rating',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(
                  labelText: 'Rating',
                  border: OutlineInputBorder(),
                ),
                value: _selectedRating,
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedRating = newValue;
                    print('Selected rating: $newValue');
                  });
                },
                items: List<DropdownMenuItem<int>>.generate(5, (int index) {
                  int value = index + 1;
                  return DropdownMenuItem<int>(
                    value: value,
                    child: Text('⭐' * value),
                  );
                }),
              ),
              const SizedBox(height: 16.0),
              CustomTextField(
                controller: descriptionController,
                label: 'Ulasan',
                maxLines: 5,
              ),
              const SizedBox(height: 65.0),
              BlocConsumer<AddJournalBloc, AddJournalState>(
                listener: (context, state) {
                  state.maybeWhen(
                    orElse: () {},
                    error: (message) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: AppColors.red,
                        ),
                      );
                    },
                    success: () {
                      dateController.clear();
                      descriptionController.clear();
                      timeController.clear();
                      _selectedClassName = null;
                      setState(() {
                        imagePath = null;
                      });
                      _clearImagePath();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ulasan berhasil ditambahkan'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainPage(),
                        ),
                      );
                    },
                  );
                },
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () {
                      return Button.filled(
                        onPressed: () {
                          final image = imagePath;
                          context.read<AddJournalBloc>().add(
                                AddJournalEvent.addJournal(
                                  date: dateController.text,
                                  time: timeController.text,
                                  description: descriptionController.text,
                                  classLists: _selectedClassName!,
                                  image: image!,
                                ),
                              );
                        },
                        label: 'Kirim Ulasan',
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
