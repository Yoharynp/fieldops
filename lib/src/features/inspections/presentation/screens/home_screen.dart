import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:field_ops/src/core/connectivity/connectivity_service.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/theme/app_shadows.dart';
import 'package:field_ops/src/features/inspections/presentation/blocs/inspections_cubit.dart';
import 'package:field_ops/src/features/inspections/presentation/widgets/inspection_card.dart';
import 'package:field_ops/src/features/inspections/presentation/screens/inspection_form_screen.dart';
import 'package:field_ops/src/shared/widgets/connectivity_banner.dart';
import 'package:field_ops/src/shared/widgets/dashboard_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<ConnectivityCubit, bool>(
          builder: (context, isConnected) {
            return ConnectivityBanner(
              isConnected: isConnected,
              child: BlocBuilder<InspectionsCubit, InspectionsState>(
                builder: (context, state) {
                  final inspections = state.inspections;
                  final syncedCount = inspections.where((i) => i.syncStatus == 1).length;
                  final pendingCount = state.pendingCount;

                  return Column(
                    children: [

                      DashboardHeader(
                        isOffline: !isConnected,
                        syncedCount: syncedCount,
                        pendingCount: pendingCount,
                      ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2, end: 0, curve: Curves.easeOut),


                      Expanded(
                        child: state.isLoading 
                          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                          : inspections.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.assignment_outlined, size: 64, color: AppColors.textSecondary)
                                        .animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No hay inspecciones',
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ).animate().fadeIn(delay: 200.ms),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(AppDimensions.lg),
                                itemCount: inspections.length,
                                itemBuilder: (context, index) {
                                  final inspection = inspections[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: AppDimensions.md),
                                    child: InspectionCard(
                                      inspection: inspection,
                                      onTap: () {

                                      },
                                    ),
                                  ).animate(
                                    delay: (100 * index).ms,
                                  ).fadeIn(
                                    duration: 500.ms,
                                    curve: Curves.easeOut,
                                  ).slideY(
                                    begin: 0.1, 
                                    end: 0,
                                    curve: Curves.easeOut,
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          boxShadow: [AppShadows.fab],
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => const InspectionFormScreen(),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  const begin = Offset(0.0, 1.0);
                  const end = Offset.zero;
                  const curve = Curves.easeInOut;
                  var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
              ),
            );
          },
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, size: 24, color: Colors.white),
        ),
      ).animate().scale(delay: 500.ms, duration: 400.ms, curve: Curves.elasticOut),
    );
  }
}
