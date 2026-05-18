import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper/main.dart';

void main() {
  testWidgets('Get In button navigates to NextPage', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(MyApp()); // remove const

    // Verify that the Get In button is present
    expect(find.text('Get In'), findsOneWidget);

    // Tap the Get In button
    await tester.tap(find.text('Get In'));
    await tester.pumpAndSettle(); // wait for navigation

    // Verify that the menu buttons appear on the NextPage
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
  });

  testWidgets('Profile page contains Edit Profile tile and navigates to EditProfilePage', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(MyApp()); // remove const

    // Tap Get In to go to NextPage
    await tester.tap(find.text('Get In'));
    await tester.pumpAndSettle();

    // Tap Profile menu button
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Verify Edit Profile tile exists
    expect(find.text('Edit Profile'), findsOneWidget);

    // Tap Edit Profile tile
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    // Verify EditProfilePage shows Save Changes button
    expect(find.text('Save Changes'), findsOneWidget);

    // Verify text fields exist
    expect(find.byType(TextField), findsNWidgets(4)); // Username, Email, Phone, Location
  });
}