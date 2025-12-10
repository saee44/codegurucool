import 'package:codegurucool/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Used for date formatting
import 'package:codegurucool/attendance_screen.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  // COLORS
  static const Color navyblue = Color(0xff0F172A);
  static const Color darkPurple = Color(0xff4C1D95);
  static const Color white = Colors.white;
  static const Color lightGrey = Color(0xffF3F4F6);

  int _selectedIndex = 0; // Tracks Home vs Profile tab
  String username = "Student";
  String email = "Loading...";
  List<dynamic> userBatches = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          setState(() {
            username = userDoc.get("username");
            email = userDoc.get("email");
            userBatches = userDoc.get("batches") ?? [];
            isLoading = false;
          });
        }
      } catch (e) {
        debugPrint("Error fetching user data: $e");
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SignIn()),
    );
  }

  // Helper to pick icons based on batch name
  IconData getBatchIcon(String batchName) {
    if (batchName.toLowerCase().contains("flutter")) return Icons.phone_android;
    if (batchName.toLowerCase().contains("dsml")) return Icons.analytics;
    if (batchName.toLowerCase().contains("jfs")) return Icons.code;
    return Icons.school;
  }

  @override
  Widget build(BuildContext context) {
    // Current Date String
    String dateStr = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      backgroundColor: lightGrey,
      
      // === BODY CONTENT (Switches based on Tab) ===
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: navyblue))
          : _selectedIndex == 0
              ? _buildHomeView(dateStr)
              : _buildProfileView(),

      // === BOTTOM NAVIGATION BAR ===
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
          },
          backgroundColor: white,
          selectedItemColor: navyblue,
          unselectedItemColor: Colors.grey[400],
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_rounded),
              label: "Dashboard",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }

  // --- VIEW 1: HOME DASHBOARD ---
 // --- VIEW 1: HOME DASHBOARD (Responsive Fix) ---
  Widget _buildHomeView(String dateStr) {
    return Column(
      children: [
        // === TOP SECTION (Blue Background) ===
        // We put the content INSIDE the container so it stretches automatically
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: navyblue,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: SafeArea(
            bottom: false, // Don't add padding at bottom of safe area here
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 40), // Extra bottom padding for curve
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded( // Added Expanded to prevent text overflow on small screens
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Good Morning,",
                              style: GoogleFonts.nunito(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                color: white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Profile Icon
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: white,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          backgroundColor: darkPurple,
                          radius: 22,
                          child: Text(
                            username.isNotEmpty ? username[0].toUpperCase() : "U",
                            style: GoogleFonts.poppins(
                              color: white, 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Date Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: white.withOpacity(0.2)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today, color: white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: GoogleFonts.nunito(
                            color: white, 
                            fontWeight: FontWeight.w600
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // === BOTTOM SECTION (White/Grey Area) ===
        // Used Expanded so it fills the rest of the screen properly
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                
                // Section Title
                Text(
                  "Mark Attendance",
                  style: GoogleFonts.poppins(
                    color: navyblue,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                
                const SizedBox(height: 15),

                // Batches Grid
                Expanded(
                  child: userBatches.isEmpty
                      ? _buildEmptyState()
                      : GridView.builder(
                          padding: const EdgeInsets.only(bottom: 20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 0.85,
                          ),
                          itemCount: userBatches.length,
                          itemBuilder: (context, index) {
                            String batchName = userBatches[index];
                            return _buildBatchCard(context, batchName);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- VIEW 2: PROFILE ---
  Widget _buildProfileView() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Big Profile Avatar
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    username.isNotEmpty ? username[0].toUpperCase() : "U",
                    style: GoogleFonts.poppins(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: navyblue,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Name & Email
              Text(
                username,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: navyblue,
                ),
              ),
              Text(
                email,
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 40),

              // Profile Options Container
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    _buildProfileOption(Icons.settings, "Settings"),
                    const Divider(),
                    _buildProfileOption(Icons.help_outline, "Help & Support"),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: logout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[50], // Light red bg
                    foregroundColor: Colors.red, // Red text/icon
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: Text(
                    "Log Out",
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: navyblue),
          const SizedBox(width: 15),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: navyblue,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  // --- WIDGET: Batch Card ---
  Widget _buildBatchCard(BuildContext context, String batchName) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AttendanceScreen(batchName: batchName),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: navyblue.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                getBatchIcon(batchName),
                color: navyblue,
                size: 28,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batchName,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navyblue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Tap to mark",
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.arrow_forward_rounded, size: 20, color: darkPurple),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 10),
          Text(
            "No batches found",
            style: GoogleFonts.poppins(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// === PLACEHOLDER ATTENDANCE SCREEN ===
