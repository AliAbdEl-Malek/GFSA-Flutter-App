import 'package:flutter/cupertino.dart';

// class MyApp1 extends StatelessWidget {
//   const MyApp1({Key ?key}) : super(key: key);
//
//   static const String _title = 'CupertinoActionSheet Sample';
//
//   @override
//   Widget build(BuildContext context) {
//     return const CupertinoApp(
//       title: _title,
//       home: ActionSheetSample(title: _title),
//     );
//   }
// }

class ActionSheetSample extends StatelessWidget {
  const ActionSheetSample({Key ?key,  this.title}) : super(key: key);

  final String ?title;

  // This shows a CupertinoModalPopup which hosts a CupertinoActionSheet.
  void _showActionSheet(BuildContext context) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => CupertinoActionSheet(
    

        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            /// This parameter indicates the action would be a default
            /// defualt behavior, turns the action's text to bold text.
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('معرض الصور'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('الملفات'),
          ),
          CupertinoActionSheetAction(
            /// This parameter indicates the action would perform
            /// a destructive action such as delete or exit and turns
            /// the action's text color to red.
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('الغاء'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(title.toString()),
      ),
      child: Center(
        child: CupertinoButton(
          onPressed: () => _showActionSheet(context),
          child: const Text('CupertinoActionSheet'),
        ),
      ),
    );
  }
}
