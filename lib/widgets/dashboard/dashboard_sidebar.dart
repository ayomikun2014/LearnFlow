import 'package:flutter/material.dart';
import 'package:learnflow/constants/dashboard_theme.dart';

// One row in the sidebar menu
class SidebarItem {
  final IconData icon;
  final String label;
  // true = this feature stays locked until the assessment is done
  final bool needsAssessment;
  const SidebarItem(this.icon, this.label, {this.needsAssessment = false});
}

const sidebarItems = [
  SidebarItem(Icons.dashboard_outlined, 'Dashboard'),
  SidebarItem(Icons.library_books_outlined, 'Practice Bank', needsAssessment: true),
  SidebarItem(Icons.mic_none_outlined, 'AI Speaking', needsAssessment: true),
  SidebarItem(Icons.edit_note_outlined, 'AI Writing', needsAssessment: true),
  SidebarItem(Icons.assignment_outlined, 'Full Mock Exams', needsAssessment: true),
  SidebarItem(Icons.spellcheck_outlined, 'Grammar Academy', needsAssessment: true),
  SidebarItem(Icons.translate_outlined, 'Vocabulary Academy', needsAssessment: true),
  SidebarItem(Icons.folder_open_outlined, 'Resource Centre'),
  SidebarItem(Icons.bar_chart_outlined, 'Progress & Analytics'),
  SidebarItem(Icons.settings_outlined, 'Settings'),
];

// Left navigation panel. Pinned (250px) on desktop, shown inside the Drawer on mobile.
class DashboardSidebar extends StatelessWidget {
  final bool hasCompletedAssessment;
  final int selectedIndex;
  final void Function(SidebarItem item, int index) onItemTap;
  final String userName;

  const DashboardSidebar({
    super.key,
    required this.hasCompletedAssessment,
    required this.selectedIndex,
    required this.onItemTap,
    this.userName = 'David Adebayo',
  });

  @override
  Widget build(BuildContext context) {
    final t = DashTheme.of(context);
    return Container(
      color: t.sidebar,
      child: SafeArea(
        child: Column(
          children: [
            _logo(),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: sidebarItems.length,
                itemBuilder: (context, i) => _menuItem(t, sidebarItems[i], i),
              ),
            ),
            _profileCard(t),
          ],
        ),
      ),
    );
  }

  // App logo and tagline at the top
  Widget _logo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.school_outlined, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IDEALABX',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  'AI IELTS & CELPIP Master',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white60, fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(DashTheme t, SidebarItem item, int index) {
    final selected = index == selectedIndex;
    final showLock = item.needsAssessment && !hasCompletedAssessment;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? t.tealBright : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onItemTap(item, index),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 19,
                  color: selected ? Colors.white : Colors.white70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white70,
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                // Small padlock while the feature is locked
                if (showLock)
                  const Icon(Icons.lock_outline, size: 15, color: Colors.white54),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Avatar, name and status badge at the bottom
  Widget _profileCard(DashTheme t) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: t.amber,
            child: const Text(
              'DA',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                if (hasCompletedAssessment)
                  Row(
                    children: [
                      Icon(Icons.workspace_premium, size: 13, color: t.amber),
                      const SizedBox(width: 4),
                      Text(
                        'Premium Member',
                        style: TextStyle(color: t.amber, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  )
                else
                  Text(
                    'Complete Setup',
                    style: TextStyle(color: t.amber, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
