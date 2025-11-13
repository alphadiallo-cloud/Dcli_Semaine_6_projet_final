import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:projets/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    // Initialize FFI for testing
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    // Mock SharedPreferences with registered user
    SharedPreferences.setMockInitialValues({
      'isLoggedIn': true,
      'username': 'testuser',
      'password': 'testpass'
    });
  });

  testWidgets('Test ajout direct d\'une nouvelle note au HomeScreen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Vérifier que nous sommes sur l'écran d'accueil (l'app commence par /home si logged in)
    expect(find.text('Mes Notes'), findsOneWidget);

    // Vérifier qu'il n'y a pas de notes initialement
    expect(find.text('Aucune note trouvée. Ajoutez-en une !'), findsOneWidget);

    // Appuyer sur le bouton flottant pour ajouter une note
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Vérifier que nous sommes sur l'écran d'édition
    expect(find.text('Nouvelle Note'), findsOneWidget);

    // Remplir le titre et le contenu
    await tester.enterText(find.byType(TextField).at(0), 'Test Note');
    await tester.enterText(find.byType(TextField).at(1), 'Test Content');

    // Appuyer sur "Sauvegarder"
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    // Vérifier que nous sommes revenus à l'écran d'accueil
    expect(find.text('Mes Notes'), findsOneWidget);

    // Vérifier que la note apparaît immédiatement dans la liste
    expect(find.text('Test Note'), findsOneWidget);
    expect(find.text('Test Content'), findsOneWidget);

    // Vérifier qu'il n'y a plus le message "Aucune note trouvée"
    expect(find.text('Aucune note trouvée. Ajoutez-en une !'), findsNothing);
  });

  testWidgets('Test modification d\'une note existante recharge la liste', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Ajouter une note d'abord
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Note to Edit');
    await tester.enterText(find.byType(TextField).at(1), 'Original Content');
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    // Vérifier que la note est là
    expect(find.text('Note to Edit'), findsOneWidget);

    // Appuyer sur la note pour l'éditer
    await tester.tap(find.text('Note to Edit'));
    await tester.pumpAndSettle();

    // Modifier le contenu
    await tester.enterText(find.byType(TextField).at(1), 'Modified Content');

    // Sauvegarder
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    // Vérifier que le contenu modifié est affiché
    expect(find.text('Modified Content'), findsOneWidget);
  });

  testWidgets('Test suppression d\'une note', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Ajouter une note
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Note to Delete');
    await tester.enterText(find.byType(TextField).at(1), 'Content to Delete');
    await tester.tap(find.text('Sauvegarder'));
    await tester.pumpAndSettle();

    // Vérifier que la note est là
    expect(find.text('Note to Delete'), findsOneWidget);

    // Appuyer sur l'icône de suppression
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    // Vérifier que le dialogue de confirmation apparaît
    expect(find.text('Confirmer la suppression'), findsOneWidget);
    expect(find.text('Êtes-vous sûr de vouloir supprimer cette note ?'), findsOneWidget);

    // Confirmer la suppression
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    // Vérifier que la note a été supprimée
    expect(find.text('Note to Delete'), findsNothing);
    expect(find.text('Aucune note trouvée. Ajoutez-en une !'), findsOneWidget);
  });
}
