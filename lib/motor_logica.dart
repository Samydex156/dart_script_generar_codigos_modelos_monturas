class MotorCodigos {
  final String alfabeto = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";

  String indexToCode(int index) {
    String res = "";
    for (int i = 0; i < 3; i++) {
      res = alfabeto[index % 36] + res;
      index ~/= 36;
    }
    return res;
  }

  int codeToIndex(String code) {
    int res = 0;
    for (int i = 0; i < code.length; i++) {
      res = res * 36 + alfabeto.indexOf(code[i].toUpperCase());
    }
    return res;
  }
}