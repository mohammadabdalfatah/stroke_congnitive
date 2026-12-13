import 'package:flutter/material.dart';

import '../../services/app_state.dart';
import '../exercises/assessment_pending_page.dart';
import '../exercises/todays_session_page.dart';
import '../home/home_page.dart';

Widget patientLandingPage() {
  final patient = AppState.instance.activeUser;
  if (patient == null || patient.assessmentStatus == 'reviewed') {
    return const HomePage();
  }
  if (patient.assessmentStatus == 'pending_review') {
    return const AssessmentPendingPage();
  }
  return const TodaysSessionPage();
}
