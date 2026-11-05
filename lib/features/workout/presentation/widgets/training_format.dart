import 'package:flutter/material.dart';

const poundsPerKilogram = 2.20462262185;
String trainingWeight(double kg, {bool imperial = false}) {
  final value = imperial ? kg * poundsPerKilogram : kg;
  final number = value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  return '$number ${imperial ? 'lb' : 'kg'}';
}
String trainingDate(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatMediumDate(date.toLocal());
String trainingDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  return hours > 0 ? '${hours}h ${minutes}m' : '${duration.inMinutes} min';
}
Future<bool> confirmTrainingAction(BuildContext context, {
  required String title, required String message, required String action,
}) async => await showDialog<bool>(context: context, builder: (context) => AlertDialog(
  title: Text(title), content: Text(message), actions: [
    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
    FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
  ],
)) ?? false;
