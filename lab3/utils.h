#define STDIN_FD  0
#define STDOUT_FD 1

int read(int __fd, const void *__buf, int __n);

void write(int __fd, const void *__buf, int __n);

void exit(int code);

void _start();

void decimalToString(int integer, char *str);

int binaryInCharToDecimal(int start, char* buffer);

void integerToBinaryTwosComplement(int integerValue, char signal, char* halfOutputBinaryTwosComplement);

void binaryTwosComplementToHexa(char* halfOutputBinaryTwosComplement, char* halfOutputHexaTwosComplement);