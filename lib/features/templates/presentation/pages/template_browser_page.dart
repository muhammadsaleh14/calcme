import 'package:calcme/features/templates/domain/entities/template.dart';
import 'package:calcme/features/templates/presentation/bloc/template_bloc.dart';
import 'package:calcme/features/templates/presentation/bloc/template_event.dart';
import 'package:calcme/features/templates/presentation/bloc/template_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TemplateBrowserPage extends StatelessWidget {
  const TemplateBrowserPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a Template'),
      ),
      body: BlocBuilder<TemplatesBloc, TemplatesState>(
        builder: (context, state) {
          if (state.status == TemplatesStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.templates.isEmpty) {
            return const Center(
              child: Text(
                'No templates found.\nSave a transaction as a template to get started.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            itemCount: state.templates.length,
            itemBuilder: (context, index) {
              final template = state.templates[index];
              return Dismissible(
                key: Key(template.id),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  context
                      .read<TemplatesBloc>()
                      .add(DeleteTemplate(templateId: template.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Template "${template.name}" deleted.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    title: Text(template.name),
                    subtitle: Text(template.expression),
                    onTap: () {
                      // Pop the screen and return the selected template object.
                      Navigator.of(context).pop(template);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}