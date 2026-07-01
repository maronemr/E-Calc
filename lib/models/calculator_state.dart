import 'package:flutter/material.dart';

enum CalculatorMode {
  comp,
  cmplx,
  stat,
  base,
  eqn,
  matrix,
  table,
  vector,
  electric,
}

enum ElectricSubMode { series, parallel, deltaStar, starDelta }
enum EqnSubMode { quad, cubic, sys2, sys3 }

class CalculatorState extends ChangeNotifier {
  CalculatorMode currentMode = CalculatorMode.comp;
  ElectricSubMode electricSubMode = ElectricSubMode.series;
  EqnSubMode eqnSubMode = EqnSubMode.quad;

  String expression = '';
  String result = '';
  double lastAnswer = 0;

  bool shiftActive = false;
  bool alphaActive = false;

  double memory = 0;
  bool hasMemory = false;

  // Electric
  List<String> seriesResistors = ['10k', '20k', '30k'];
  List<String> parallelResistors = ['10k', '20k', '30k'];
  String dsR12 = '10k', dsR23 = '20k', dsR31 = '30k';
  String sdR1 = '10k', sdR2 = '20k', sdR3 = '30k';
  String electricResult = '';

  // CMPLX
  String cmplxZ1 = '3+4i', cmplxZ2 = '1-2i', cmplxResult = '';

  // STAT
  String statData = '1,2,3,4,5', statResult = '';

  // BASE
  String baseInput = '255', baseDec = '', baseBin = '', baseOct = '', baseHex = '';
  int baseFrom = 10;

  // EQN
  Map<String, String> eqnInputs = {};
  String eqnResult = '';

  // MATRIX
  List<List<String>> matrixA = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9']
  ];
  List<List<String>> matrixB = [
    ['9', '8', '7'],
    ['6', '5', '4'],
    ['3', '2', '1']
  ];
  String matrixResult = '';

  // TABLE
  String tableFx = 'x^2';
  double tableStart = 0, tableEnd = 5;
  int tablePoints = 6;
  String tableResult = '';

  // VECTOR
  String vecU1 = '1', vecU2 = '2', vecU3 = '3';
  String vecV1 = '4', vecV2 = '5', vecV3 = '6';
  String vecResult = '';

  bool isRadian = false;

  void setMode(CalculatorMode mode) {
    currentMode = mode;
    shiftActive = false;
    alphaActive = false;
    notifyListeners();
  }

  void setElectricSubMode(ElectricSubMode mode) {
    electricSubMode = mode;
    electricResult = '';
    notifyListeners();
  }

  void setEqnSubMode(EqnSubMode mode) {
    eqnSubMode = mode;
    eqnResult = '';
    notifyListeners();
  }

  void appendToExpression(String value) {
    if (shiftActive) shiftActive = false;
    expression += value;
    notifyListeners();
  }

  void setExpression(String value) {
    expression = value;
    notifyListeners();
  }

  void setResult(String value) {
    result = value;
    notifyListeners();
  }

  void clearAll() {
    expression = '';
    result = '';
    shiftActive = false;
    alphaActive = false;
    notifyListeners();
  }

  void backspace() {
    if (expression.isNotEmpty) {
      expression = expression.substring(0, expression.length - 1);
      notifyListeners();
    }
  }

  void toggleShift() {
    shiftActive = !shiftActive;
    if (shiftActive) alphaActive = false;
    notifyListeners();
  }

  void toggleAlpha() {
    alphaActive = !alphaActive;
    if (alphaActive) shiftActive = false;
    notifyListeners();
  }

  void insertFraction() {
    expression += '( )/( )';
    notifyListeners();
  }

  void toggleSign() {
    if (expression.isEmpty) {
      expression = '-';
    } else {
      expression = '(-($expression))';
    }
    notifyListeners();
  }

  void memoryPlus() {
    final val = double.tryParse(result);
    if (val != null) {
      memory += val;
      hasMemory = true;
      notifyListeners();
    }
  }

  void memoryMinus() {
    final val = double.tryParse(result);
    if (val != null) {
      memory -= val;
      hasMemory = true;
      notifyListeners();
    }
  }

  void memoryRecall() {
    if (hasMemory) {
      expression += memory.toString();
      notifyListeners();
    }
  }

  void memoryClear() {
    memory = 0;
    hasMemory = false;
    notifyListeners();
  }

  void updateSeriesResistors(List<String> resistors) {
    seriesResistors = resistors;
    notifyListeners();
  }

  void updateParallelResistors(List<String> resistors) {
    parallelResistors = resistors;
    notifyListeners();
  }

  void setElectricResult(String value) {
    electricResult = value;
    notifyListeners();
  }

  void setCmplxResult(String value) {
    cmplxResult = value;
    notifyListeners();
  }

  void setStatResult(String value) {
    statResult = value;
    notifyListeners();
  }

  void setBaseResults(String dec, String bin, String oct, String hex) {
    baseDec = dec;
    baseBin = bin;
    baseOct = oct;
    baseHex = hex;
    notifyListeners();
  }

  void setEqnResult(String value) {
    eqnResult = value;
    notifyListeners();
  }

  void setMatrixResult(String value) {
    matrixResult = value;
    notifyListeners();
  }

  void setTableResult(String value) {
    tableResult = value;
    notifyListeners();
  }

  void setVecResult(String value) {
    vecResult = value;
    notifyListeners();
  }
}