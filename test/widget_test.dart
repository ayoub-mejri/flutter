// Test basique pour l'application To-Do
// Ce test vérifie que l'application démarre correctement

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_to_do_app/main.dart';

void main() {
  testWidgets('App should launch without errors', (WidgetTester tester) async {
    // ✅ Construire l'application et déclencher un frame
    await tester.pumpWidget(MyApp());

    // ✅ Attendre que tous les widgets soient chargés
    await tester.pumpAndSettle();

    // ✅ Vérifier que l'application démarre sans crash
    expect(find.byType(MaterialApp), findsOneWidget);

    // Note: Ce test de base vérifie simplement que l'app démarre.
    // Vous pouvez ajouter plus de tests spécifiques à votre To-Do app.
  });

  testWidgets('Should find key widgets in the app', (WidgetTester tester) async {
    // ✅ Lancer l'application
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    // ✅ Vérifier que certains widgets clés existent
    // Adaptez ces tests selon votre UI réelle

    // Exemple: chercher un Scaffold (la structure de base)
    expect(find.byType(Scaffold), findsWidgets);

    // Si vous avez un FloatingActionButton pour ajouter des tâches
    // expect(find.byType(FloatingActionButton), findsOneWidget);

    // Si vous avez un titre "My Tasks" ou similaire
    // expect(find.text('My Tasks'), findsOneWidget);
  });
}