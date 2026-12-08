import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_header.dart';

class OtpBoxes extends StatefulWidget {
  const OtpBoxes({
    super.key,
    required this.onType,
    this.onDone,
  });

  final ValueChanged<String> onType;
  final ValueChanged<String>? onDone;

  @override
  State<OtpBoxes> createState() => OtpBoxesState();
}

class OtpBoxesState extends State<OtpBoxes> {
  final List<TextEditingController> ctrls = [];
  final List<FocusNode> nodes = [];

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 6; i++) {
      ctrls.add(TextEditingController());
      var node = FocusNode();
      node.addListener(() {
        if (mounted) setState(() {});
      });
      nodes.add(node);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && nodes.isNotEmpty) {
        nodes[0].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (var c in ctrls) {
      c.dispose();
    }
    for (var f in nodes) {
      f.dispose();
    }
    super.dispose();
  }

  void reset() {
    for (var c in ctrls) {
      c.clear();
    }
    nodes[0].requestFocus();
    widget.onType('');
  }

  String readCode() {
    var s = '';
    for (var c in ctrls) {
      s += c.text;
    }
    return s;
  }

  void changed(int idx, String val) {
    var nums = val.replaceAll(RegExp(r'\D'), '');
    if (nums.length > 1) {
      for (var i = 0; i < 6; i++) {
        ctrls[i].text = i < nums.length ? nums[i] : '';
      }
      var next = nums.length.clamp(0, 5);
      nodes[next].requestFocus();
    } else if (nums.isNotEmpty) {
      ctrls[idx].text = nums;
      ctrls[idx].selection = const TextSelection.collapsed(offset: 1);
      if (idx < 5) {
        nodes[idx + 1].requestFocus();
      } else {
        nodes[idx].unfocus();
      }
    }

    var code = readCode();
    widget.onType(code);
    if (code.length == 6) {
      widget.onDone?.call(code);
    }
  }

  KeyEventResult onKey(int idx, KeyEvent ev) {
    if (ev is KeyDownEvent &&
        ev.logicalKey == LogicalKeyboardKey.backspace &&
        ctrls[idx].text.isEmpty &&
        idx > 0) {
      ctrls[idx - 1].clear();
      nodes[idx - 1].requestFocus();
      widget.onType(readCode());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 6; i++)
          SizedBox(
            width: 40,
            height: 44,
            child: Focus(
              onKeyEvent: (node, ev) => onKey(i, ev),
              child: TextField(
                key: Key('otp_box_$i'),
                controller: ctrls[i],
                focusNode: nodes[i],
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 6,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: darkText,
                ),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: nodes[i].hasFocus
                      ? Colors.white
                      : const Color(0xFFF8FAFC),
                  contentPadding: EdgeInsets.zero,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: ctrls[i].text.isNotEmpty
                          ? primaryRed.withValues(alpha: 0.45)
                          : boxBorder,
                      width: 1.1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: primaryRed,
                      width: 1.6,
                    ),
                  ),
                ),
                onChanged: (v) => changed(i, v),
              ),
            ),
          ),
      ],
    );
  }
}
