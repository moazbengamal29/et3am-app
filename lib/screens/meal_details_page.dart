  import 'package:flutter/material.dart';
  import '../models/meal.dart';

  class MealDetailsPage extends StatelessWidget {
    final Meal meal;

    MealDetailsPage({required this.meal});

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: Text(meal.title)),
        body: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Text(meal.description),
              SizedBox(height: 10),
              Text("Price: ${meal.price}"),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {},
                child: Text("حجز"),
              )
            ],
          ),
        ),
      );
    }
  }