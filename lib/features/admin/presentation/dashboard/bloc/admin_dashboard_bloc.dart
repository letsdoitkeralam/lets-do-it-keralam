import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/services/admin_service.dart';
import 'admin_dashboard_event.dart';
import 'admin_dashboard_state.dart';

class AdminDashboardBloc
    extends Bloc<AdminDashboardEvent, AdminDashboardState> {
  final AdminService _adminService = AdminService.instance;

  AdminDashboardBloc() : super(AdminDashboardState()) {
    on<FetchAdminStats>((event, emit) async {
      emit(state.copyWith(isLoadingStats: true, errorMessage: () => null));
      try {
        final stats = await _adminService.getStats();
        emit(state.copyWith(stats: stats, isLoadingStats: false));
      } catch (e) {
        emit(state.copyWith(
          isLoadingStats: false,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<SignOutAdmin>((event, emit) async {
      try {
        await FirebaseAuth.instance.signOut();
        emit(state.copyWith(isLoggedOut: true));
      } catch (e) {
        emit(state.copyWith(errorMessage: () => e.toString()));
      }
    });
  }
}
