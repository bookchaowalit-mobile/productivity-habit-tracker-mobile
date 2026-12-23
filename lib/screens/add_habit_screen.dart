import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';

const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// What the user chose when editing an existing habit.
sealed class HabitEdit {
  const HabitEdit();
}

class HabitSaved extends HabitEdit {
  final Habit habit;
  const HabitSaved(this.habit);
}

class HabitDeleted extends HabitEdit {
  const HabitDeleted();
}

/// Adds a habit, or edits [habit] when it is given.
class AddHabitScreen extends StatefulWidget {
  final Habit? habit;
  const AddHabitScreen({super.key, this.habit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late final _schedule = {...?widget.habit?.schedule};
  bool _missingSchedule = false;

  @override
  void initState() {
    super.initState();
    if (widget.habit == null) _schedule.addAll([1, 2, 3, 4, 5, 6, 7]);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final validName = _formKey.currentState!.validate();
    setState(() => _missingSchedule = _schedule.isEmpty);
    if (!validName || _schedule.isEmpty) return;
    final current = widget.habit;
    Navigator.pop(
      context,
      HabitSaved(Habit(
        id: current?.id ?? const Uuid().v4(),
        name: _name.text,
        schedule: _schedule,
        completions: current?.completions ?? const {},
      )),
    );
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this habit?'),
        content: const Text('Its check-offs and streak are deleted too.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context, const HabitDeleted());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.habit == null ? 'Add habit' : 'Edit habit')),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _name,
                autofocus: widget.habit == null,
                maxLength: Habit.maxNameLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                    labelText: 'Habit name', hintText: 'Read ten pages'),
                validator: Habit.validateName,
              ),
              const SizedBox(height: 24),
              const Text('Repeat on'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: List.generate(7, (index) {
                  final day = index + 1;
                  return FilterChip(
                    label: Text(weekdayLabels[index]),
                    selected: _schedule.contains(day),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _schedule.add(day);
                      } else {
                        _schedule.remove(day);
                      }
                      _missingSchedule = _schedule.isEmpty;
                    }),
                  );
                }),
              ),
              if (_missingSchedule)
                Text('Choose at least one day.',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: const Text('Save habit')),
              if (widget.habit != null)
                TextButton(
                  onPressed: _delete,
                  child: const Text('Delete habit'),
                ),
            ],
          ),
        ),
      );
}
