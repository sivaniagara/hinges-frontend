
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/failure.dart';
import '../../domain/repository/auth_repository.dart';
import '../../domain/usecase/sign_up_usecase.dart';
import '../data_source/firebase_auth_data_source.dart';
import '../data_source/remote_auth_data_source.dart';

class AuthRepositoryImp extends AuthRepository {
  final FirebaseAuthDataSource firebaseAuthDataSource;
  final RemoteAuthDataSource remoteAuthDataSource;

  AuthRepositoryImp({
    required this.firebaseAuthDataSource,
    required this.remoteAuthDataSource,
  });

  // EMAIL SIGN UP
  @override
  Future<Either<Failure, UserCredential>> signUp(
      SignUpParams params,
      ) async {
    try {
      if (!params.agreeTermsAndCondition) {
        return Left(
          ServerFailure(
            'Please confirm that you agree to the Terms and Conditions to proceed.',
          ),
        );
      }

      UserCredential userCredential;

      try {
        userCredential = await firebaseAuthDataSource
            .registerEmailIdAndPasswordInFirebaseAuth(
          userName: '',
          phoneNumber: '',
          emailId: params.emailId,
          password: params.password,
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          userCredential = await FirebaseAuth.instance
              .signInWithEmailAndPassword(
            email: params.emailId,
            password: params.password,
          );
        } else {
          return Left(
            ServerFailure(e.message ?? 'Signup failed'),
          );
        }
      }

      final user = userCredential.user;

      if (user == null) {
        return Left(
          ServerFailure('User creation failed'),
        );
      }

      final response =
      await remoteAuthDataSource.storeUserInDb(
        uid: user.uid,
        email: params.emailId,
        userName: params.userName,
        phoneNumber: params.phoneNumber,
      );

      if (response['status'] == 200) {
        return Right(userCredential);
      }

      return Left(
        ServerFailure(
          response['message'] ?? 'Failed to store user',
        ),
      );
    } catch (e) {
      return Left(
        ServerFailure('Signup failed: $e'),
      );
    }
  }

  // DELETE FIREBASE USER
 // Future<void> _deleteFirebaseUser(
 //     User user,
 //     String email,
 //     String password,
 //     ) async {
 //   try {
 //     final credential = EmailAuthProvider.credential(
  //      email: email,
  //      password: password,
  //    );

  //    await user.reauthenticateWithCredential(credential);
  //    await user.delete();
  //  } catch (e) {
  //    debugPrint('Failed to delete Firebase user: $e');
  //  }
  //}

  // FORGOT PASSWORD
  @override
  Future<Either<Failure, void>> forgotPassword(
      String email,
      ) async {
    try {
      await firebaseAuthDataSource.forgotPassword(email);
      return const Right(null);
    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  // GOOGLE SIGN-IN
  @override
  Future<Either<Failure, UserCredential>>
  signInWithGoogle() async {
    try {
      final userCredential =
      await firebaseAuthDataSource.signInWithGoogle();

      // Handle Google Sign-In cancellation.
      if (userCredential == null) {
        debugPrint('Google Sign-In cancelled');

        return Left(
          ServerFailure('GOOGLE_SIGN_IN_CANCELLED'),
        );
      }

      return Right(userCredential);

    } on FirebaseAuthException catch (e) {
      debugPrint(
        'Firebase Google login error: ${e.code}',
      );

      if (e.code == 'network-request-failed') {
        return Left(
          ServerFailure(
            'Please check your internet connection and try again.',
          ),
        );
      }

      return Left(
        ServerFailure(
          e.message ?? 'Google Sign-In failed.',
        ),
      );

    } catch (e) {
      debugPrint('Error Google login: $e');

      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  // GUEST LOGIN
  @override
  Future<Either<Failure, UserCredential>>
  signInAnonymously() async {
    try {
      final userCredential =
      await firebaseAuthDataSource.signInAnonymously();

      return Right(userCredential);

    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  // UPDATE USER DETAILS
  @override
  Future<Either<Failure, void>> updateUserDetailsInDb({
    required String userId,
    required String userName,
    String? userEmailId,
    required String userMobileNumber,
    required int authProvider,
    String? profilePath,
    required DateTime createdAt,
  }) async {
    try {
      final response =
      await remoteAuthDataSource.updateUserDetails(
        userId: userId,
        userName: userName,
        userEmailId: userEmailId,
        userMobileNumber: userMobileNumber,
        authProvider: authProvider,
        profilePath: profilePath,
        createdAt: createdAt,
      );

      if (response['status'] == 200) {
        return const Right(null);
      }

      return Left(
        ServerFailure(
          response['message'] ??
              'Failed to update user details',
        ),
      );

    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }

  // SYNC GUEST USER
  @override
  Future<Either<Failure, void>> syncGuestUser({
    required String userId,
    required String userName,
  }) async {
    try {
      final response =
      await remoteAuthDataSource.syncGuestUser(
        userId: userId,
        userName: userName,
      );

      if (response['status'] == 200) {
        return const Right(null);
      }

      return Left(
        ServerFailure(
          response['message'] ??
              'Failed to sync guest user',
        ),
      );

    } catch (e) {
      return Left(
        ServerFailure(e.toString()),
      );
    }
  }
}

