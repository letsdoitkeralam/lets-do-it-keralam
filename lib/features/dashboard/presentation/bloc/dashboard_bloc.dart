import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/donor_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DonorService _donorService = DonorService();

  DashboardBloc() : super(DashboardState()) {
    on<LoadDashboard>((event, emit) async {
      if (event.initialDonor != null) {
        emit(state.copyWith(
          isLoading: false,
          currentDonor: () => event.initialDonor,
        ));
      } else {
        await _fetchProfile(emit);
      }
    });

    on<RefreshDashboardProfile>((event, emit) async {
      await _fetchProfile(emit);
    });

    on<UpdateTab>((event, emit) {
      emit(state.copyWith(currentIndex: event.index));
    });

    on<ToggleAvailability>((event, emit) async {
      if (state.currentDonor == null) return;
      final oldDonor = state.currentDonor!;
      final newDonor = oldDonor.copyWith(isAvailable: event.isAvailable);

      emit(state.copyWith(currentDonor: () => newDonor));

      try {
        await _donorService.saveDonorProfile(newDonor);
      } catch (e) {
        emit(state.copyWith(
          currentDonor: () => oldDonor,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<UpdateProfile>((event, emit) async {
      if (state.currentDonor == null) return;
      final oldDonor = state.currentDonor!;
      final newDonor = event.updatedDonor;

      emit(state.copyWith(currentDonor: () => newDonor));

      try {
        await _donorService.saveDonorProfile(newDonor);
      } catch (e) {
        emit(state.copyWith(
          currentDonor: () => oldDonor,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<ClearDashboardError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });
  }

  Future<void> _fetchProfile(Emitter<DashboardState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: () => null));
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final donor = await _donorService.getDonorProfile(uid);
        if (donor != null) {
          emit(state.copyWith(isLoading: false, currentDonor: () => donor));
        } else {
          final registeredUser = await _donorService.getRegisteredUser(uid);
          final fallbackDonor = DonorModel(
            donorId: uid,
            donorDisplayId: DonorModel.generateDisplayId(uid),
            name: registeredUser?.name ?? '',
            bloodGroup: '',
            age: 0,
            phone: registeredUser?.phone ?? '',
            email: registeredUser?.email ??
                FirebaseAuth.instance.currentUser?.email ??
                '',
            location: '',
            lastDonationDate: '',
            isAvailable: false,
            panchayat: '',
            constituency: '',
            district: '',
            state: '',
          );
          emit(state.copyWith(
              isLoading: false, currentDonor: () => fallbackDonor));
        }
      } else {
        emit(state.copyWith(
            isLoading: false,
            errorMessage: () => "User is not logged in."));
      }
    } catch (e) {
      emit(state.copyWith(
          isLoading: false, errorMessage: () => e.toString()));
    }
  }
}
