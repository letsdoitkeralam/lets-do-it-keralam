import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'warning_event.dart';
import 'warning_state.dart';

class WarningBloc extends Bloc<WarningEvent, WarningState> {
  StreamSubscription? _userSubscription;

  WarningBloc() : super(WarningState()) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _userSubscription = FirebaseFirestore.instance
          .collection('registered_users')
          .doc(uid)
          .snapshots()
          .listen(
        (snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data();
            
            // Check status first
            final status = data?['status'] as String?;
            final removalReason = data?['removalReason'] as String?;
            if (status == 'removed') {
              add(ShowRemoval(removalReason ?? "Your account has been removed by the administrator."));
              return;
            }

            final warning = data?['warningMessage'] as String?;
            if (warning != null && warning.trim().isNotEmpty) {
              add(ShowWarning(warning));
            } else {
              add(ClearWarning());
            }
          }
        },
        onError: (_) {},
      );
    }

    on<ShowWarning>((event, emit) {
      emit(WarningState(
        warningMessage: event.message,
        isShowingDialog: true,
        isShowingRemovalDialog: false,
        removalMessage: null,
      ));
    });

    on<ShowRemoval>((event, emit) {
      emit(WarningState(
        warningMessage: null,
        isShowingDialog: false,
        isShowingRemovalDialog: true,
        removalMessage: event.message,
      ));
    });

    on<ClearWarning>((event, emit) {
      emit(WarningState(
        warningMessage: null,
        removalMessage: null,
        isShowingDialog: false,
        isShowingRemovalDialog: false,
      ));
    });

    on<DismissWarning>((event, emit) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        try {
          await FirebaseFirestore.instance
              .collection('registered_users')
              .doc(uid)
              .update({'warningMessage': FieldValue.delete()});
        } catch (_) {}
      }
      emit(WarningState(
        warningMessage: null,
        removalMessage: null,
        isShowingDialog: false,
        isShowingRemovalDialog: false,
      ));
    });
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
