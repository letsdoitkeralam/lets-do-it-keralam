import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:blood_group/features/auth/data/models/registered_user_model.dart';
import 'admin_user_detail_screen.dart';

class AdminUserListScreen extends StatefulWidget {
  final bool onlyDonors;

  const AdminUserListScreen({
    super.key,
    this.onlyDonors = false,
  });

  @override
  State<AdminUserListScreen> createState() => _AdminUserListScreenState();
}

class _AdminUserListScreenState extends State<AdminUserListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  int _visibleCount = 15;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: AppColors.creamBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkCrimson,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.onlyDonors ? "Registered Donors" : "Registered Users",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val.trim().toLowerCase();
                    _visibleCount = 15; // Reset limit on search query change
                  });
                },
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: "Search user by name, email, phone...",
                  hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMedium,
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppColors.textMedium,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = "";
                              _visibleCount = 15;
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.creamAccent,
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.deepBloodRed,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            // Stream List View
            Expanded(
              child: StreamBuilder<List<RegisteredUserModel>>(
                stream: AdminService.instance.getRegisteredUsersStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(
                          AppColors.deepBloodRed,
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          "Error loading users: ${snapshot.error}",
                          style: AppTextStyles.cardBodyUnselected.copyWith(
                            color: AppColors.deepBloodRed,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final allUsers = snapshot.data ?? [];

                  // Apply search query filter
                  final filteredUsers = allUsers.where((user) {
                    if (widget.onlyDonors && !user.isDonor) return false;
                    if (_searchQuery.isEmpty) return true;
                    return user.name.toLowerCase().contains(_searchQuery) ||
                        user.email.toLowerCase().contains(_searchQuery) ||
                        user.phone.toLowerCase().contains(_searchQuery);
                  }).toList();

                  // Sort users: Donors first, then alphabetical name
                  filteredUsers.sort((a, b) {
                    if (a.isDonor && !b.isDonor) return -1;
                    if (!a.isDonor && b.isDonor) return 1;
                    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
                  });

                  if (filteredUsers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.softRose.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.people_outline_rounded,
                              color: AppColors.textMedium.withOpacity(0.6),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty
                                ? (widget.onlyDonors
                                    ? "No registered donors yet!"
                                    : "No registered users yet!")
                                : "No matching users found",
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 16,
                              color: AppColors.darkCrimson,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _searchQuery.isEmpty
                                ? (widget.onlyDonors
                                    ? "Wait for users to register as donors."
                                    : "Wait for new signups to register.")
                                : "Try refining your search terms.",
                            style: AppTextStyles.cardBodyUnselected,
                          ),
                        ],
                      ),
                    );
                  }

                  final pagedUsers = filteredUsers.take(_visibleCount).toList();

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: pagedUsers.length +
                        (filteredUsers.length > _visibleCount ? 1 : 0),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == pagedUsers.length) {
                        // See More button at the end
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Center(
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _visibleCount += 20;
                                });
                              },
                              icon: const Icon(
                                Icons.expand_more_rounded,
                                color: AppColors.deepBloodRed,
                              ),
                              label: Text(
                                "See More",
                                style: AppTextStyles.cardBodyUnselected.copyWith(
                                  color: AppColors.deepBloodRed,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      final user = pagedUsers[index];

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  AdminUserDetailScreen(user: user),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.creamCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.creamAccent,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.creamDark.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: user.isDonor
                                      ? AppColors.softRose
                                      : AppColors.creamAccent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  user.isDonor
                                      ? Icons.water_drop_rounded
                                      : Icons.person_rounded,
                                  color: user.isDonor
                                      ? AppColors.deepBloodRed
                                      : AppColors.textMedium,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      style: AppTextStyles.cardTitleUnselected
                                          .copyWith(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      user.email,
                                      style: AppTextStyles.cardBodyUnselected
                                          .copyWith(
                                        fontSize: 12,
                                        color: AppColors.textMedium,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: user.isDonor
                                      ? AppColors.deepBloodRed
                                      : AppColors.textLight.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  user.isDonor ? "Donor" : "User",
                                  style: AppTextStyles.cardBodySelected.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: user.isDonor
                                        ? Colors.white
                                        : AppColors.textMedium,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
