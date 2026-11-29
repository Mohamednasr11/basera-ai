import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/usecases/create_project_usecase.dart';
import '../../domain/usecases/patch_project_step_usecase.dart';

part 'plan_your_project_state.dart';

class PlanYourProjectCubit extends Cubit<PlanYourProjectState> {
  final CreateProjectUseCase createProjectUseCase;
  final PatchProjectStepUseCase patchProjectStepUseCase;

  String? currentProjectId;
  int currentStep = 0;
  final Map<String, dynamic> accumulatedProfile = {};

  PlanYourProjectCubit({
    required this.createProjectUseCase,
    required this.patchProjectStepUseCase,
  }) : super(PlanYourProjectInitialState());

  Future<void> initProject({required String fieldId}) async {
    emit(PlanYourProjectLoadingState());
    final body = {
      'field_id': fieldId,
      'goals': ['new_product_evaluation'],
      'data_mode': 'collecting',
    };
    final result = await createProjectUseCase(body);
    result.fold(
      (failure) => emit(PlanYourProjectErrorState(failure.message)),
      (project) {
        currentProjectId = project.id;
        currentStep = 1;
        accumulatedProfile.addAll(project.profile);
        emit(PlanYourProjectStepState(currentStep: currentStep, project: project));
      },
    );
  }

  Future<void> submitStep({required int step, required Map<String, dynamic> stepProfile}) async {
    if (currentProjectId == null) {
      emit(const PlanYourProjectErrorState('لم يتم إنشاء المشروع بعد'));
      return;
    }
    emit(PlanYourProjectLoadingState());
    final result = await patchProjectStepUseCase(
      PatchStepParams(projectId: currentProjectId!, step: step, profile: stepProfile),
    );
    result.fold(
      (failure) => emit(PlanYourProjectErrorState(failure.message)),
      (project) {
        currentStep = step < 5 ? step + 1 : step;
        accumulatedProfile.addAll(project.profile);
        emit(PlanYourProjectStepState(currentStep: currentStep, project: project));
      },
    );
  }
}
