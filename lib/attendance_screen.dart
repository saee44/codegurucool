import 'package:codegurucool/scan_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatefulWidget {
  final String batchName;
  const AttendanceScreen({super.key, required this.batchName});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  // COLORS
  static const Color navyblue = Color(0xff0F172A);
  static const Color white = Colors.white;
  static const Color lightGrey = Color(0xffF8FAFC);
  static const Color greenActive = Color(0xff2CBB5D); // LeetCode Green
  static const Color emptyColor = Color(0xffE2E8F0);
  static const Color textDark = Color(0xff1E293B);

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Auto-scroll to the end (Today)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  // --- LOGIC: Mark Attendance ---
  Future<void> markAttendance() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DateTime now = DateTime.now();
    String docId = DateFormat('yyyy-MM-dd').format(now);

    DocumentReference dayRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("attendance")
        .doc(widget.batchName)
        .collection("history")
        .doc(docId);

    await dayRef.set({
      "date": now,
      "count": 1,
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Success! Attendance marked for ${widget.batchName}"),
        backgroundColor: greenActive,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGrey,
      appBar: AppBar(
        backgroundColor: lightGrey,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: navyblue),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.batchName,
          style: GoogleFonts.poppins(color: navyblue, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      // === CENTERED QR BUTTON ===
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final scannedCode = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanScreen()),
            );

            if (scannedCode == "codegurucool_attendance") {
              markAttendance();
            } else if (scannedCode != null) {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Invalid QR Code!"),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          backgroundColor: navyblue,
          icon: const Icon(Icons.qr_code_scanner, color: white),
          label: Text("Scan QR Code", style:
              GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        ),
      ),

      // === BODY ===
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(FirebaseAuth.instance.currentUser?.uid)
              .collection("attendance")
              .doc(widget.batchName)
              .collection("history")
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: navyblue));
            }

            // 1. Process Data
            List<DateTime> presentDates = [];
            if (snapshot.hasData) {
              for (var doc in snapshot.data!.docs) {
                try {
                  presentDates.add(DateFormat('yyyy-MM-dd').parse(doc.id));
                } catch (_) {}
              }
            }

            // Sort dates (Newest first)
            presentDates.sort((a, b) => b.compareTo(a));

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100), // Space for FAB
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // === BATCH HEADER CARD ===
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [navyblue, Color(0xff334155)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: navyblue.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "Current Batch",
                            style: GoogleFonts.nunito(color: white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.batchName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "Total Days Present: ${presentDates.length}",
                          style: GoogleFonts.nunito(color: Colors.white70, fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // === HEATMAP HEADER ===
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            "Attendance",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Last 12 Months",
                          style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // === FIXED HEATMAP CONTAINER ===
                  Container(
                    // Removed fixed height here to solve "overflow by 0.4px"
                    color: white,
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                    child: _buildLeetCodeHeatmap(presentDates),
                  ),

                  const SizedBox(height: 30),

                  // === RECENT ACTIVITY TITLE ===
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      "Recent Activity",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // === LIST ===
                  _buildRecentActivityList(presentDates),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // --- ALIGNED HEATMAP WIDGET ---
  Widget _buildLeetCodeHeatmap(List<DateTime> presentDates) {
    // 1. Setup Dates
    DateTime today = DateTime.now();
    // Align to the Sunday of 52 weeks ago to ensure grid starts clean
    int dayDifference = today.weekday % 7; 
    DateTime endOfCurrentWeek = today.add(Duration(days: 6 - dayDifference));
    DateTime startDate = endOfCurrentWeek.subtract(const Duration(days: 364));

    // 2. Standardized Dimensions (Key to fixing alignment)
    const double boxSize = 12.0;
    const double gap = 4.0;
    const double columnWidth = boxSize + gap; // Exact width for both Header and Grid

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // === LEFT LABELS (Mon, Wed, Fri) ===
        Padding(
          padding: const EdgeInsets.only(top: 20, right: 8), // Matches Month Label padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 0 (Sun) - Hidden
              SizedBox(height: columnWidth, child: const Text("", style: TextStyle(fontSize: 10))),
              // Row 1 (Mon)
              SizedBox(height: columnWidth, child: const Text("Mon", style: TextStyle(fontSize: 10, color: Colors.grey, height: 1.0))),
              // Row 2 (Tue) - Hidden
              SizedBox(height: columnWidth),
              // Row 3 (Wed)
              SizedBox(height: columnWidth, child: const Text("Wed", style: TextStyle(fontSize: 10, color: Colors.grey, height: 1.0))),
              // Row 4 (Thu) - Hidden
              SizedBox(height: columnWidth),
              // Row 5 (Fri)
              SizedBox(height: columnWidth, child: const Text("Fri", style: TextStyle(fontSize: 10, color: Colors.grey, height: 1.0))),
            ],
          ),
        ),

        // === SCROLLABLE GRID ===
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. MONTH LABELS ROW
                Row(
                  children: List.generate(53, (colIndex) {
                    DateTime colDate = startDate.add(Duration(days: colIndex * 7));
                    // Logic: Show label if it's the 1st week of the month, or first col
                    bool isNewMonth = colDate.day <= 7 || colIndex == 0;
                    
                    // Prevention: Don't show if previous week was same month
                    if (colIndex > 0) {
                      DateTime prevDate = startDate.add(Duration(days: (colIndex - 1) * 7));
                      isNewMonth = colDate.month != prevDate.month;
                    }

                    return Container(
                      width: columnWidth, // STRICT WIDTH
                      alignment: Alignment.bottomLeft,
                      padding: const EdgeInsets.only(bottom: 4),
                      child: isNewMonth
                          ? Text(
                              DateFormat('MMM').format(colDate),
                              style: const TextStyle(
                                fontSize: 10, 
                                fontWeight: FontWeight.bold, 
                                color: navyblue
                              ),
                              overflow: TextOverflow.visible,
                              softWrap: false,
                            )
                          : const SizedBox(),
                    );
                  }),
                ),

                // 2. THE GRID
                Row(
                  children: List.generate(53, (colIndex) {
                    return Column(
                      children: List.generate(7, (rowIndex) {
                        DateTime cellDate = startDate.add(Duration(days: (colIndex * 7) + rowIndex));

                        // Future Date Check
                        if (cellDate.isAfter(today)) {
                          return Container(
                            width: boxSize,
                            height: boxSize,
                            margin: const EdgeInsets.only(right: gap, bottom: gap),
                          );
                        }

                        bool isPresent = presentDates.any((d) =>
                            d.year == cellDate.year &&
                            d.month == cellDate.month &&
                            d.day == cellDate.day);

                        return Tooltip(
                          message: "${DateFormat('MMM d').format(cellDate)}: ${isPresent ? 'Present' : 'Absent'}",
                          triggerMode: TooltipTriggerMode.longPress,
                          child: Container(
                            width: boxSize,
                            height: boxSize,
                            // STRICT MARGINS
                            margin: const EdgeInsets.only(right: gap, bottom: gap), 
                            decoration: BoxDecoration(
                              color: isPresent ? greenActive : emptyColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- RECENT ACTIVITY LIST ---
  Widget _buildRecentActivityList(List<DateTime> dates) {
    if (dates.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text("No attendance marked yet.", style: GoogleFonts.nunito(color: Colors.grey)),
        ),
      );
    }

    int count = dates.length > 5 ? 5 : dates.length;

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        DateTime date = dates[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: greenActive.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: greenActive, size: 20),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('MMMM d, yyyy').format(date),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: textDark,
                    ),
                  ),
                  Text(
                    "Marked via QR Scan",
                    style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: greenActive,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Present",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}