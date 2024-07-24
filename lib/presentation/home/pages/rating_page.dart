import 'package:fath_school/core/components/buttons.dart';
import 'package:fath_school/core/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fath_school/presentation/home/bloc/add_rating/add_rating_bloc.dart';
import 'package:fath_school/core/components/custom_text_field.dart';
import 'package:fath_school/presentation/home/pages/main_page.dart';

class RatingPage extends StatefulWidget {
  const RatingPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RatingPageState createState() => _RatingPageState();
}

class _RatingPageState extends State<RatingPage> {
  late final TextEditingController rateController;
  int? _selectedRating;

  @override
  void initState() {
    super.initState();
    rateController = TextEditingController();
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
                    // print('Selected rating: $newValue');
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
                controller: rateController,
                label: 'Ulasan',
                maxLines: 5,
              ),
              const SizedBox(height: 65.0),
              BlocConsumer<AddRatingBloc, AddRatingState>(
                listener: (context, state) {
                  state.maybeWhen(
                    failure: (error) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: AppColors.red,
                        ),
                      );
                    },
                    success: (message) {
                      rateController.clear();
                      _selectedRating = null; // Clear selected rating
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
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
                    orElse: () {},
                  );
                },
                builder: (context, state) {
                  return state.maybeWhen(
                    orElse: () {
                      return Button.filled(
                        onPressed: () {
                          if (_selectedRating == null ||
                              rateController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please select a rating and provide a comment.'),
                                backgroundColor: AppColors.red,
                              ),
                            );
                          } else {
                            context.read<AddRatingBloc>().add(
                                  AddRatingEvent.addRating(
                                    rating: _selectedRating!,
                                    comment: rateController.text,
                                  ),
                                );
                          }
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
