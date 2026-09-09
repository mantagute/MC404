#define STDIN_FD  0
#define STDOUT_FD 1

int binaryInCharToDecimal(int start, char* buffer) {
    int result = 0;
    for (int i = start ; i > 0 ; i--) {
        if (buffer[i] - '0' != 0) {
            int aux = 1;
            for (int index = 0; index < start - i; index++) {
                aux = aux * 2;
            }
            result = result + aux;
        }
        else {
            continue;
        }
    }
    return result;
}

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

int main(){

    char buffer[32];

    int n = read(STDIN_FD, (void*) buffer, 32);

    char signal = buffer[0] == '1' ? '-' : '+';

    int rawExponent = binaryInCharToDecimal(8, buffer);

    int exponent = rawExponent - 127;

    int integerValue = defineInteger(exponent, buffer);

    char halfOutput[20];

    char finalOutput[21];

    int finalOutputLength = 0;
    
    /* IEEE 754 -> integer */
    /* integer -> decimal */
    int_para_string(integerValue, halfOutput);

    formatDecimalOutput(halfOutput, &finalOutputLength, finalOutput, signal, integerValue);


    write(STDOUT_FD, (void*) finalOutput, finalOutputLength);
    



  /* integer -> binary */
  /* binary -> hexadecimal */

    return 0;
}