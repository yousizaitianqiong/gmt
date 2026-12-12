#include "gmt.h"
#include <string.h>

/* Read past the first block of headers and check that the table owns a copy. */
static int check_headers (void *API, unsigned int mode) {
	struct GMT_VECTOR *V;
	struct GMT_DATASET *D;
	char input[GMT_VF_LEN], expected[32];

	V = GMT_Read_Data (API, GMT_IS_VECTOR, GMT_IS_FILE, GMT_IS_POINT, GMT_READ_NORMAL, NULL, "headers.txt", NULL);
	if (!V || V->n_headers != 9) return EXIT_FAILURE;
	for (unsigned int k = 0; k < V->n_headers; k++) {
		snprintf (expected, sizeof (expected), "# header %u", k);
		if (!V->header[k] || strcmp (V->header[k], expected)) return EXIT_FAILURE;
	}
	if (GMT_Open_VirtualFile (API, GMT_IS_DATASET|GMT_VIA_VECTOR, GMT_IS_POINT, GMT_IN|mode, V, input)) return EXIT_FAILURE;
	D = GMT_Read_Data (API, GMT_IS_DATASET, GMT_IS_FILE, GMT_IS_POINT, GMT_READ_NORMAL, NULL, input, NULL);
	if (GMT_Close_VirtualFile (API, input)) return EXIT_FAILURE;
	if (!D || D->n_tables != 1 || D->table[0]->n_headers != V->n_headers) return EXIT_FAILURE;
	for (unsigned int k = 0; k < V->n_headers; k++) {
		char *text = D->table[0]->header[k];
		if (!text || text == V->header[k] || strcmp (text, V->header[k])) return EXIT_FAILURE;
	}
	if (GMT_Set_Comment (API, GMT_IS_VECTOR, GMT_COMMENT_IS_RESET, "new", V)) return EXIT_FAILURE;
	return (V->n_headers != 1 || strcmp (V->header[0], "new") || strcmp (D->table[0]->header[0], "# header 0"));
}

/* Pass explicit color slice boundaries to makecpt through one vector virtual file. */
int main (int argc, char *argv[]) {
	void *API;
	struct GMT_VECTOR *V;
	uint64_t dim[4] = {1, 4, GMT_DOUBLE, 0};
	double z[4] = {0, 1, 4, 9};
	unsigned int family = GMT_IS_DATASET|GMT_VIA_VECTOR;
	unsigned int mode = (argc > 1 && !strcmp (argv[argc-1], "-duplicate")) ? GMT_IS_DUPLICATE : GMT_IS_REFERENCE;
	char input[GMT_VF_LEN], args[GMT_VF_LEN + 64];
	int status = EXIT_FAILURE;

	if ((API = GMT_Create_Session (argv[0], 2U, GMT_SESSION_EXTERNAL, NULL)) == NULL) return EXIT_FAILURE;
	if (argc > 1 && !strcmp (argv[1], "-headers")) {
		status = check_headers (API, mode);
		goto done;
	}
	V = GMT_Create_Data (API, family, GMT_IS_POINT, GMT_CONTAINER_ONLY, dim, NULL, NULL, 0, 0, NULL);
	if (!V || GMT_Put_Vector (API, V, 0, GMT_DOUBLE, z)) goto done;
	if (GMT_Set_Comment (API, GMT_IS_VECTOR, GMT_COMMENT_IS_TEXT, "LIST", V)) goto done;
	if (GMT_Open_VirtualFile (API, family, GMT_IS_POINT, GMT_IN|mode, V, input)) goto done;
	snprintf (args, sizeof (args), "-Cred,green,blue -T%s", input);
	status = GMT_Call_Module (API, "makecpt", GMT_MODULE_CMD, args);
	if (GMT_Close_VirtualFile (API, input)) status = EXIT_FAILURE;
done:
	if (GMT_Destroy_Session (API)) return EXIT_FAILURE;
	return status;
}
