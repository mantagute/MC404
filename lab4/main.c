#include "utils.h"

unsigned int multiply(unsigned int multiplicand, unsigned int multiplier) {

    /* multiply logic */

    unsigned int result = 0;

    while (multiplier != 0) {
        if (multiplier & 1) {
            result = result + multiplicand;

        }

        multiplier = multiplier >> 1;
        multiplicand = multiplicand << 1;
    }

    return result;
}

void getRemainderAndQuotient(unsigned int* RemainderAndQuotient, unsigned int dividend, unsigned int divisor) {

    /* divide logic */

    int mask = 1;
    unsigned int remainder = 0;
    unsigned int quotient = 0;
    
    for (int i = 31 ; i >= 0 ; i--) {
        remainder = ( remainder << 1 | dividend >> i & mask);
        if (remainder >= divisor) {
            quotient = (quotient << 1 | mask ); 
            remainder = remainder - divisor;
        }
        else {
            quotient = (quotient << 1);
        }
    }

    RemainderAndQuotient[0] = remainder;
    RemainderAndQuotient[1] = quotient;
}

unsigned int arrayOfDigitisToInteger(int* numberDigits) {

    int start = DIGITS - 1;
    int result = 0;

    for (int i = start ; i >= 0; i--) {
        int aux = 1;
        for (int index = 0; index < start - i; index++) {
            aux = multiply(aux, 10);
        }
        result = result + multiply(numberDigits[i], aux);
    }

    return result;
}

void decimalToString(unsigned int integer, char *str, unsigned int* RemainderAndQuotient) {

    for (int i = 7 - 1; i >= 0; i--) {
        getRemainderAndQuotient(RemainderAndQuotient, integer, 10);
        str[i] = (RemainderAndQuotient[0]) + '0';
        integer = RemainderAndQuotient[1];
    }
    str[7] = '\n';
    str[7 + 1] = '\0';
}

int main() {

    char buffer[10];

    int firstNumberDigits[DIGITS];

    int secondNumberDigits[DIGITS];

    unsigned int RemainderAndQuotient[2];

    /* program logic */

    int n = read(STDIN_FD, (void *)buffer, 10);

    for (int i = 0 ; i < DIGITS ; i ++) {
        firstNumberDigits[i] = buffer[i] - '0';
        secondNumberDigits[i] = buffer[i + 6] - '0';
    }

    char operation = buffer[4];

    unsigned int firstNumber = arrayOfDigitisToInteger(firstNumberDigits);
    unsigned int secondNumber = arrayOfDigitisToInteger(secondNumberDigits);

    unsigned int result = 0;

    switch (operation) {
    case '*':
        result = multiply(firstNumber, secondNumber);
        break;
    case '/':
        getRemainderAndQuotient(RemainderAndQuotient, firstNumber, secondNumber);
        result = RemainderAndQuotient[1];
        break;
    case '%':
        getRemainderAndQuotient(RemainderAndQuotient, firstNumber, secondNumber);
        result = RemainderAndQuotient[0];
    }

    char formattedOutput[9] = {'0','0','0','0','0','0','0'};

    decimalToString(result, formattedOutput, RemainderAndQuotient);

    write(STDOUT_FD, (void *)formattedOutput, 9);

    return 0;
}