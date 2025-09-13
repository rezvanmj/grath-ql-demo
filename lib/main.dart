import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

void main() async {
  await initHiveForFlutter();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final HttpLink httpLink = HttpLink('https://countries.trevorblades.com/');

  @override
  Widget build(BuildContext context) {
    ValueNotifier<GraphQLClient> client = ValueNotifier(
      GraphQLClient(
        link: httpLink,
        cache: GraphQLCache(store: HiveStore()),
      ),
    );

    return GraphQLProvider(
      client: client,
      child: MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: Text('GraphQL Demo')),
          body: Query(
            options: QueryOptions(
              document: gql(r'''
                query {
                  country(code: "IR") {
                    name
                    capital
                    emoji
                  }
                }
              '''),
            ),
            builder: (result, {fetchMore, refetch}) {
              if (result.isLoading)
                return Center(child: CircularProgressIndicator());
              if (result.hasException) return Text(result.exception.toString());

              final country = result.data!['country'];
              return Center(
                child: Text(
                  '${country['emoji']} ${country['name']} --- ${country['capital']}',
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
