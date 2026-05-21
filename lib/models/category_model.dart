/// Represents a task category (e.g. Schedule, Assignment, Activity, Project).
///
/// Currently a simple value object holding just a [title]. Extended in the
/// future to include an icon, color, or description without breaking callers.
class CategoryModel {
  final String title;

  CategoryModel({required this.title});
}
