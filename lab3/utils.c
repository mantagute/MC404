int read(int __fd, const void *__buf, int __n){
    int ret_val;
    __asm__ __volatile__(
    "mv a0, %1           # file descriptor\n"
    "mv a1, %2           # buffer \n"
    "mv a2, %3           # size \n"
    "li a7, 63           # syscall write code (63) \n"
    "ecall               # invoke syscall \n"
    "mv %0, a0           # move return value to ret_val\n"
    : "=r"(ret_val)  // Output list
    : "r"(__fd), "r"(__buf), "r"(__n)    // Input list
    : "a0", "a1", "a2", "a7"
    );
    return ret_val;
}

void write(int __fd, const void *__buf, int __n)
{
    __asm__ __volatile__(
    "mv a0, %0           # file descriptor\n"
    "mv a1, %1           # buffer \n"
    "mv a2, %2           # size \n"
    "li a7, 64           # syscall write (64) \n"
    "ecall"
    :   // Output list
    :"r"(__fd), "r"(__buf), "r"(__n)    // Input list
    : "a0", "a1", "a2", "a7"
    );
}

void exit(int code)
{
    __asm__ __volatile__(
    "mv a0, %0           # return code\n"
    "li a7, 93           # syscall exit (64) \n"
    "ecall"
    :   // Output list
    :"r"(code)    // Input list
    : "a0", "a7"
    );
}


void _start()
{
    int ret_code = main();
    exit(ret_code);
}

// Algoritmo para conversão generalizada de int i.e (10) -> char ("10"). Uso de AI overview, google.
void decimalToString(int integer, char *str) {
    int i = 0;

    if (integer == 0) {
        str[i] = '0';
        str[i + 1] = '\0';
        return;
    }

    while (integer > 0) {
        str[i] = (integer % 10) + '0';
        integer /= 10;
        i++;
    }

    str[i] = '\0'; 

    // Inverte a string para colocar na ordem correta
    int start = 0;
    int end = i - 1;
    while (start < end) {
        char temp = str[start];
        str[start] = str[end];
        str[end] = temp;
        start++;
        end--;
    }
}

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

void integerToBinaryTwosComplement(int integerValue, char signal, char* halfOutputBinaryTwosComplement) {
    for (int i = 0 ; i < 32 ; i ++) {
        halfOutputBinaryTwosComplement[i] = integerValue % 2;
        integerValue = integerValue / 2;
    }

    if (signal == '-') {
        for (int i = 0 ; i < 32 ; i++) {
            if (halfOutputBinaryTwosComplement[i] == 0) {
                halfOutputBinaryTwosComplement[i] = 1;
            }
            else {
                halfOutputBinaryTwosComplement[i] = 0;
            }
        }
        int carry = 1;
        for (int i = 0 ; i < 32 ; i++) {
            int tempResult = halfOutputBinaryTwosComplement[i] + carry;
            if (tempResult == 1) {
                halfOutputBinaryTwosComplement[i] = 1;
                carry = 0;
            }
            else {
                halfOutputBinaryTwosComplement[i] = 0;
            }

            if (carry == 0) {
                break;
            }
        }
    }
}

void binaryTwosComplementToHexa(char* halfOutputBinaryTwosComplement, char* halfOutputHexaTwosComplement) {

    char buffer[4];
    int bit = 4;
    int block = 0;
    int hexaDigit = 0;

    for (int i = 31 ; i >= 0 ; i--) {
        buffer[4 - bit] = halfOutputBinaryTwosComplement[i] + '0';

        bit--;

        if (bit == 0) {
            hexaDigit = binaryInCharToDecimal(3, buffer);
            halfOutputHexaTwosComplement[block] = (hexaDigit >= 10) ? (hexaDigit - 10) + 'a' : hexaDigit + '0';

            bit = 4;
            block++;
        }
    }

    halfOutputHexaTwosComplement[block] = '\0';
}