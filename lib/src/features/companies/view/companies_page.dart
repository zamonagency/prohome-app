import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/settings_controller.dart';
import '../../../common/constants/illustrations.dart';
import '../../../common/widgets/list_search_field.dart';
import '../../../common/widgets/paged_list.dart';
import '../company_repository.dart';
import '../widgets/company_card.dart';

class CompaniesPage extends ConsumerStatefulWidget {
  const CompaniesPage({super.key});

  @override
  ConsumerState<CompaniesPage> createState() => _CompaniesPageState();
}

class _CompaniesPageState extends ConsumerState<CompaniesPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s('cat.companies'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: ListSearchField(
              controller: _search,
              onSearch: (q) => setState(() => _query = q),
            ),
          ),
          Expanded(
            child: AppPagedList(
              key: ValueKey(_query),
              fetch: (page) => ref
                  .read(companyRepositoryProvider)
                  .list(page: page, search: _query.isEmpty ? null : _query),
              itemBuilder: (_, c, _) => CompanyCard(company: c),
              emptyImage: AppIllustrations.repair,
            ),
          ),
        ],
      ),
    );
  }
}
