#include "utils.h"

#define STDIN_FD  0
#define STDOUT_FD 1

int defineInteger(int exponent, char* buffer) {
    
    if (exponent < 0) {
        return 0;
    }
    else {
        char Mantissa[24];
        Mantissa[0] = '1';
        for (int i = 9 ; i < 32 ; i++ ) {
            Mantissa[i - 8] = buffer[i];
        }
        return (binaryInCharToDecimal(exponent, Mantissa));
    }
}

void formatDecimalOutput(char* halfOutput, int* finalOutputLength, char* finalOutput, char signal, int integerValue) {

    int aux = 0;
    
    if (signal == '-' && integerValue != 0) {
        finalOutput[0] = '-';
        aux++;
    }

    int index = 0;

    while (halfOutput[index] != '\0') {
        finalOutput[aux] = halfOutput[index];
        aux++;
        index++;
    }


    finalOutput[aux] = '\n';
    aux++;
    finalOutput[aux] = '\0';
    *finalOutputLength = aux;

}

void formatBinaryBigEndianOutput(char* halfOutput, int* finalOutputLength, char* finalOutput) {

    int aux = 0;

    finalOutput[0] = '0';
    finalOutput[1] = 'b';

    aux = aux + 2;

    for (int i = 31 ; i >= 0 ; i--){
        finalOutput[aux] = halfOutput[i] + '0';
        aux++;
    }

    finalOutput[aux] = '\n';

    aux++;

    finalOutput[aux] = '\0';
    
    *finalOutputLength = aux;
}

void formatBinaryLittleEndianOutput(char* halfOutput, int* finalOutputLength, char* finalOutput) {
    int aux = 0;

    finalOutput[0] = '0';
    finalOutput[1] = 'b';

    aux = aux + 2;

    for (int byte = 0; byte < 4; byte++) {
        for (int bit = 7; bit >= 0; bit--) {
            finalOutput[aux] = halfOutput[byte * 8 + bit] + '0';
            aux++;
        }
    }

    finalOutput[aux] = '\n';
    aux++;
    finalOutput[aux] = '\0';
    
    *finalOutputLength = aux;
}

void formatHexaBigEndianOutput(char* halfOutput, int* finalOutputLength, char* finalOutput ) {
    int aux = 0;

    finalOutput[0] = '0';
    finalOutput[1] = 'x';

    aux = aux + 2;

    for (int i = 0; i < 8; i++){
        finalOutput[aux] = halfOutput[i];
        aux++;
    }

    finalOutput[aux] = '\n';

    aux++;

    finalOutput[aux] = '\0';
    
    *finalOutputLength = aux;
}

void formatHexaLittleEndianOutput(char* halfOutput, int* finalOutputLength, char* finalOutput ) {
    int aux = 0;

    finalOutput[0] = '0';
    finalOutput[1] = 'x';

    aux = aux + 2;

    for (int byte = 3; byte >= 0; byte--) {
        for (int bit = 0; bit < 2; bit++) {
            finalOutput[aux] = halfOutput[byte * 2 + bit];
            aux++;
        }
    }

    finalOutput[aux] = '\n';
    aux++;
    finalOutput[aux] = '\0';
    
    *finalOutputLength = aux;
}

int main(){

    char buffer[32];

    int n = read(STDIN_FD, (void*) buffer, 32);

    char signal = buffer[0] == '1' ? '-' : '+';

    int rawExponent = binaryInCharToDecimal(8, buffer);

    int exponent = rawExponent - 127;

    int integerValue = defineInteger(exponent, buffer);

    char halfOutputDecimal[20];

    char finalOutputDecimal[21];

    char halfOutputBinaryTwosComplement[32];

    char finalOutputBinaryTwosComplement[36];

    char halfOutputHexaTwosComplement[9];

    char finalOutputHexaTwosComplement[12];

    int finalOutputLength = 0;
    
    /* IEEE 754 -> integer */
    /* integer -> decimal */
    decimalToString(integerValue, halfOutputDecimal);

    formatDecimalOutput(halfOutputDecimal, &finalOutputLength, finalOutputDecimal, signal, integerValue);


    write(STDOUT_FD, (void*) finalOutputDecimal, finalOutputLength);
    
    /* integer -> binary */

    integerToBinaryTwosComplement(integerValue, signal, halfOutputBinaryTwosComplement);

    formatBinaryBigEndianOutput(halfOutputBinaryTwosComplement, &finalOutputLength, finalOutputBinaryTwosComplement);

    write(STDOUT_FD, (void*) finalOutputBinaryTwosComplement, finalOutputLength);

    formatBinaryLittleEndianOutput(halfOutputBinaryTwosComplement, &finalOutputLength, finalOutputBinaryTwosComplement);

    write(STDOUT_FD, (void*) finalOutputBinaryTwosComplement, finalOutputLength);

    /* binary -> hexadecimal */

    binaryTwosComplementToHexa(halfOutputBinaryTwosComplement, halfOutputHexaTwosComplement);

    formatHexaBigEndianOutput(halfOutputHexaTwosComplement, &finalOutputLength, finalOutputHexaTwosComplement);

    write(STDOUT_FD, (void*) finalOutputHexaTwosComplement, finalOutputLength);

    formatHexaLittleEndianOutput(halfOutputHexaTwosComplement, &finalOutputLength, finalOutputHexaTwosComplement);

    write(STDOUT_FD, (void*) finalOutputHexaTwosComplement, finalOutputLength);

    return 0;
}