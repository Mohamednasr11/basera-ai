import 'package:flutter_bloc/flutter_bloc.dart';
import 'wizard_state.dart';

class WizardCubit extends Cubit<WizardState> {
  WizardCubit() : super(const WizardState());

  void setStep(int step) {
    if (state.activeStep != step && !isClosed) {
      emit(state.copyWith(activeStep: step));
    }
  }

  void nextStep() {
    if (state.activeStep < 6 && !isClosed) {
      emit(state.copyWith(activeStep: state.activeStep + 1));
    }
  }

  void previousStep() {
    if (state.activeStep > 1 && !isClosed) {
      emit(state.copyWith(activeStep: state.activeStep - 1));
    }
  }

  void selectStage(String stage) {
    if (state.selectedStage != stage && !isClosed) {
      emit(state.copyWith(selectedStage: stage));
    }
  }

  void toggleAudienceSegment(String segment) {
    if (isClosed) return;
    final list = List<String>.from(state.selectedAudienceSegments);
    if (list.contains(segment)) {
      list.remove(segment);
    } else {
      list.add(segment);
    }
    emit(state.copyWith(selectedAudienceSegments: list));
  }

  void togglePainPoint(String point) {
    if (isClosed) return;
    final list = List<String>.from(state.selectedPainPoints);
    if (list.contains(point)) {
      list.remove(point);
    } else {
      list.add(point);
    }
    emit(state.copyWith(selectedPainPoints: list));
  }

  void selectDemandStrength(String strength) {
    if (state.selectedDemandStrength != strength && !isClosed) {
      emit(state.copyWith(selectedDemandStrength: strength));
    }
  }

  void toggleNumbersUnknown() {
    if (!isClosed) {
      emit(state.copyWith(numbersUnknown: !state.numbersUnknown));
    }
  }

  void selectTestedWithCustomers(String val) {
    if (state.selectedTestedWithCustomers != val && !isClosed) {
      emit(state.copyWith(selectedTestedWithCustomers: val));
    }
  }

  void selectOnlineOnly(String val) {
    if (state.selectedOnlineOnly != val && !isClosed) {
      emit(state.copyWith(selectedOnlineOnly: val));
    }
  }

  void selectConfidence(String val) {
    if (state.selectedConfidence != val && !isClosed) {
      emit(state.copyWith(selectedConfidence: val));
    }
  }
}
