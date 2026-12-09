import 'package:flutter/material.dart';
import 'package:logix_app/controller/new_request_controller.dart';




class DataTableCustom extends StatelessWidget {

  final   NewRequestFormController controller;
  // Replace this with your dynamic data source


   DataTableCustom({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return controller.newTableList.value.isEmpty?SizedBox():
    SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: controller.newTableList.value
            .map(
              (col) => DataColumn(label: Text(col.attributeName.toString(), style: Theme.of(context).textTheme.headlineSmall)),
        )
            .toList()
          ..add(DataColumn(label: SizedBox())),
        rows: controller.dynamicDataTable
            .asMap()
            .entries
            .map(
              (entry) {
            final data = entry.value;
            final index = entry.key;
            return DataRow(
              cells: [
                ...controller.newTableList.value
                    .map(
                      (col) => DataCell(Text(data[col.iD.toString()]??"", style: Theme.of(context).textTheme.displaySmall)),
                )
                    .toList()
                  ..add(
                    DataCell(
                      IconButton(
                        icon: Icon(Icons.remove,),
                        onPressed: () {
                          // Handle row removal based on the index.
                          controller.removeRow(index);
                          // You need to implement the removeRow method in your controller.
                          // It should remove the row with the provided index from dynamicDataTable.
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        )
            .toList(),
      ),
    );

  }
}
