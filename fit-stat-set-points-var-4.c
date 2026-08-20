#include <math.h>
#include <gsl/gsl_matrix.h>
#include <gsl/gsl_blas.h>


/**
 * This function takes a double and gives back a double
 * It computes the logistic function (i.e. the inverse of the logit link function)
 * @param x, the double value e.g. a normally distributed number
 * @return logistic(x), the double value e.g. a number between 0 and 1
 */
double mathfunction_logistic(const double x){
	double value = 1.0/(1.0 + exp(-x));
	return value;
}

/**
 * This function takes a gsl_vector and modifies its second argument (another gsl_vector)
 * It computes the softmax function (e.g. for multinomial logistic regression)
 * @param x, vector of double values e.g. a vector of normally distributed numbers
 * @param result, softmax(x), e.g. a vector of numbers between 0 and 1 that sum to 1
 */
void mathfunction_softmax(const gsl_vector *x, gsl_vector *result){
	/* Elementwise exponentiation */
	size_t index=0;
	for(index=0; index < x->size; index++){
		gsl_vector_set(result, index, exp(gsl_vector_get(x, index)));
	}
	
	/* Sum for the scaling coeficient */
	double scale = 0.0;
	for(index=0; index < x->size; index++){
		scale += gsl_vector_get(result, index);
	}
	
	/* Multiply all elements of result by 1/scale */
	gsl_blas_dscal(1/scale, result);
}


void function_dynam(const double tstart, const double tend, size_t regime, const gsl_vector *xstart,
	double *param, size_t n_gparam, const gsl_vector *co_variate,
	void (*g)(double, size_t, const gsl_vector *, double *, size_t, const gsl_vector *, gsl_vector *),
	gsl_vector *x_tend){
	switch (regime) {
		case 0:
			gsl_vector_set(x_tend, 0, (param[16] + gsl_vector_get(xstart, 4)) + param[0] * (gsl_vector_get(xstart, 0) - (param[16] + gsl_vector_get(xstart, 4))) + param[1] * (gsl_vector_get(xstart, 1) - (param[17] + gsl_vector_get(xstart, 5))) + param[2] * (gsl_vector_get(xstart, 2) - (param[18] + gsl_vector_get(xstart, 6))) + param[3] * (gsl_vector_get(xstart, 3) - (param[19] + gsl_vector_get(xstart, 7))));
			gsl_vector_set(x_tend, 1, (param[17] + gsl_vector_get(xstart, 5)) + param[4] * (gsl_vector_get(xstart, 0) - (param[16] + gsl_vector_get(xstart, 4))) + param[5] * (gsl_vector_get(xstart, 1) - (param[17] + gsl_vector_get(xstart, 5))) + param[6] * (gsl_vector_get(xstart, 2) - (param[18] + gsl_vector_get(xstart, 6))) + param[7] * (gsl_vector_get(xstart, 3) - (param[19] + gsl_vector_get(xstart, 7))));
			gsl_vector_set(x_tend, 2, (param[18] + gsl_vector_get(xstart, 6)) + param[8] * (gsl_vector_get(xstart, 0) - (param[16] + gsl_vector_get(xstart, 4))) + param[9] * (gsl_vector_get(xstart, 1) - (param[17] + gsl_vector_get(xstart, 5))) + param[10] * (gsl_vector_get(xstart, 2) - (param[18] + gsl_vector_get(xstart, 6))) + param[11] * (gsl_vector_get(xstart, 3) - (param[19] + gsl_vector_get(xstart, 7))));
			gsl_vector_set(x_tend, 3, (param[19] + gsl_vector_get(xstart, 7)) + param[12] * (gsl_vector_get(xstart, 0) - (param[16] + gsl_vector_get(xstart, 4))) + param[13] * (gsl_vector_get(xstart, 1) - (param[17] + gsl_vector_get(xstart, 5))) + param[14] * (gsl_vector_get(xstart, 2) - (param[18] + gsl_vector_get(xstart, 6))) + param[15] * (gsl_vector_get(xstart, 3) - (param[19] + gsl_vector_get(xstart, 7))));
			gsl_vector_set(x_tend, 4, gsl_vector_get(xstart, 4));
			gsl_vector_set(x_tend, 5, gsl_vector_get(xstart, 5));
			gsl_vector_set(x_tend, 6, gsl_vector_get(xstart, 6));
			gsl_vector_set(x_tend, 7, gsl_vector_get(xstart, 7));
			break;
	}
}

void function_jacob_dynam(const double tstart, const double tend, size_t regime, const gsl_vector *xstart,
	double *param, size_t num_func_param, const gsl_vector *co_variate,
	void (*g)(double, size_t, double *, const gsl_vector *, gsl_matrix *),
	gsl_matrix *Jx){
	switch (regime) {
		case 0:
			gsl_matrix_set(Jx, 0, 0, param[0]);
			gsl_matrix_set(Jx, 0, 1, param[1]);
			gsl_matrix_set(Jx, 0, 2, param[2]);
			gsl_matrix_set(Jx, 0, 3, param[3]);
			gsl_matrix_set(Jx, 0, 4, 1 - param[0]);
			gsl_matrix_set(Jx, 0, 5, -param[1]);
			gsl_matrix_set(Jx, 0, 6, -param[2]);
			gsl_matrix_set(Jx, 0, 7, -param[3]);
			gsl_matrix_set(Jx, 1, 0, param[4]);
			gsl_matrix_set(Jx, 1, 1, param[5]);
			gsl_matrix_set(Jx, 1, 2, param[6]);
			gsl_matrix_set(Jx, 1, 3, param[7]);
			gsl_matrix_set(Jx, 1, 4, -param[4]);
			gsl_matrix_set(Jx, 1, 5, 1 - param[5]);
			gsl_matrix_set(Jx, 1, 6, -param[6]);
			gsl_matrix_set(Jx, 1, 7, -param[7]);
			gsl_matrix_set(Jx, 2, 0, param[8]);
			gsl_matrix_set(Jx, 2, 1, param[9]);
			gsl_matrix_set(Jx, 2, 2, param[10]);
			gsl_matrix_set(Jx, 2, 3, param[11]);
			gsl_matrix_set(Jx, 2, 4, -param[8]);
			gsl_matrix_set(Jx, 2, 5, -param[9]);
			gsl_matrix_set(Jx, 2, 6, 1 - param[10]);
			gsl_matrix_set(Jx, 2, 7, -param[11]);
			gsl_matrix_set(Jx, 3, 0, param[12]);
			gsl_matrix_set(Jx, 3, 1, param[13]);
			gsl_matrix_set(Jx, 3, 2, param[14]);
			gsl_matrix_set(Jx, 3, 3, param[15]);
			gsl_matrix_set(Jx, 3, 4, -param[12]);
			gsl_matrix_set(Jx, 3, 5, -param[13]);
			gsl_matrix_set(Jx, 3, 6, -param[14]);
			gsl_matrix_set(Jx, 3, 7, 1 - param[15]);
			gsl_matrix_set(Jx, 4, 0, 0);
			gsl_matrix_set(Jx, 4, 1, 0);
			gsl_matrix_set(Jx, 4, 2, 0);
			gsl_matrix_set(Jx, 4, 3, 0);
			gsl_matrix_set(Jx, 4, 4, 1);
			gsl_matrix_set(Jx, 4, 5, 0);
			gsl_matrix_set(Jx, 4, 6, 0);
			gsl_matrix_set(Jx, 4, 7, 0);
			gsl_matrix_set(Jx, 5, 0, 0);
			gsl_matrix_set(Jx, 5, 1, 0);
			gsl_matrix_set(Jx, 5, 2, 0);
			gsl_matrix_set(Jx, 5, 3, 0);
			gsl_matrix_set(Jx, 5, 4, 0);
			gsl_matrix_set(Jx, 5, 5, 1);
			gsl_matrix_set(Jx, 5, 6, 0);
			gsl_matrix_set(Jx, 5, 7, 0);
			gsl_matrix_set(Jx, 6, 0, 0);
			gsl_matrix_set(Jx, 6, 1, 0);
			gsl_matrix_set(Jx, 6, 2, 0);
			gsl_matrix_set(Jx, 6, 3, 0);
			gsl_matrix_set(Jx, 6, 4, 0);
			gsl_matrix_set(Jx, 6, 5, 0);
			gsl_matrix_set(Jx, 6, 6, 1);
			gsl_matrix_set(Jx, 6, 7, 0);
			gsl_matrix_set(Jx, 7, 0, 0);
			gsl_matrix_set(Jx, 7, 1, 0);
			gsl_matrix_set(Jx, 7, 2, 0);
			gsl_matrix_set(Jx, 7, 3, 0);
			gsl_matrix_set(Jx, 7, 4, 0);
			gsl_matrix_set(Jx, 7, 5, 0);
			gsl_matrix_set(Jx, 7, 6, 0);
			gsl_matrix_set(Jx, 7, 7, 1);
			break;
	}
}

void function_measurement(size_t t, size_t regime, double *param, const gsl_vector *eta, const gsl_vector *co_variate, gsl_matrix *Ht, gsl_vector *y){


	gsl_matrix_set(Ht, 0, 0, 1);
	gsl_matrix_set(Ht, 1, 1, 1);
	gsl_matrix_set(Ht, 2, 2, 1);
	gsl_matrix_set(Ht, 3, 3, 1);
 
	gsl_blas_dgemv(CblasNoTrans, 1.0, Ht, eta, 0.0, y);
 
}



void function_noise_cov(size_t t, size_t regime, double *param, gsl_matrix *y_noise_cov, gsl_matrix *eta_noise_cov){


	gsl_matrix_set(eta_noise_cov, 0, 0, param[20]);
	gsl_matrix_set(eta_noise_cov, 1, 0, param[21]);
	gsl_matrix_set(eta_noise_cov, 2, 0, param[22]);
	gsl_matrix_set(eta_noise_cov, 3, 0, param[23]);
	gsl_matrix_set(eta_noise_cov, 0, 1, param[21]);
	gsl_matrix_set(eta_noise_cov, 1, 1, param[24]);
	gsl_matrix_set(eta_noise_cov, 2, 1, param[25]);
	gsl_matrix_set(eta_noise_cov, 3, 1, param[26]);
	gsl_matrix_set(eta_noise_cov, 0, 2, param[22]);
	gsl_matrix_set(eta_noise_cov, 1, 2, param[25]);
	gsl_matrix_set(eta_noise_cov, 2, 2, param[27]);
	gsl_matrix_set(eta_noise_cov, 3, 2, param[28]);
	gsl_matrix_set(eta_noise_cov, 0, 3, param[23]);
	gsl_matrix_set(eta_noise_cov, 1, 3, param[26]);
	gsl_matrix_set(eta_noise_cov, 2, 3, param[28]);
	gsl_matrix_set(eta_noise_cov, 3, 3, param[29]);
	gsl_matrix_set(eta_noise_cov, 4, 4, -13.8155105579643);
	gsl_matrix_set(eta_noise_cov, 5, 5, -13.8155105579643);
	gsl_matrix_set(eta_noise_cov, 6, 6, -13.8155105579643);
	gsl_matrix_set(eta_noise_cov, 7, 7, -13.8155105579643);

	gsl_matrix_set(y_noise_cov, 0, 0, -9.21034037197618);
	gsl_matrix_set(y_noise_cov, 1, 1, -9.21034037197618);
	gsl_matrix_set(y_noise_cov, 2, 2, -9.21034037197618);
	gsl_matrix_set(y_noise_cov, 3, 3, -9.21034037197618);
 
}



void function_initial_condition(double *param, gsl_vector **co_variate, gsl_vector **pr_0, gsl_vector **eta_0, gsl_matrix **error_cov_0, size_t *index_sbj){
	
	gsl_vector *Pvector = gsl_vector_calloc(1);
	gsl_vector *Pintercept = gsl_vector_calloc(1);
	gsl_vector *Padd = gsl_vector_calloc(1);
	gsl_vector *Preset = gsl_vector_calloc(1);
	gsl_vector_set(Pvector, 0, 1);
	gsl_vector_add(Padd, Pvector);
	gsl_vector_add(Padd, Pintercept);
	gsl_vector_add(Preset, Pvector);
	gsl_vector_add(Preset, Pintercept);
	gsl_vector *eta_local = gsl_vector_calloc(8);
	size_t num_regime=pr_0[0]->size;
	size_t dim_latent_var=error_cov_0[0]->size1;
	size_t num_sbj=(eta_0[0]->size)/(dim_latent_var);
	size_t i;
	size_t regime;
	for(regime=0; regime < num_regime; regime++){
		for(i=0; i < num_sbj; i++){
			gsl_vector_set(eta_local, 0, 1.94358974358974);
			gsl_vector_set(eta_local, 1, 0.752421652421652);
			gsl_vector_set(eta_local, 2, 1.12820512820513);
			gsl_vector_set(eta_local, 3, 4.41025641025641);
			gsl_vector_set(eta_0[regime], i*dim_latent_var+0, gsl_vector_get(eta_local, 0));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+1, gsl_vector_get(eta_local, 1));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+2, gsl_vector_get(eta_local, 2));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+3, gsl_vector_get(eta_local, 3));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+4, gsl_vector_get(eta_local, 4));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+5, gsl_vector_get(eta_local, 5));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+6, gsl_vector_get(eta_local, 6));
			gsl_vector_set(eta_0[regime], i*dim_latent_var+7, gsl_vector_get(eta_local, 7));
			gsl_vector_set_zero(eta_local);
		}
	gsl_matrix_set((error_cov_0)[regime], 0, 0, -0.730909308842702);
	gsl_matrix_set((error_cov_0)[regime], 1, 0, -0.26655672967022);
	gsl_matrix_set((error_cov_0)[regime], 2, 0, 0.157524455531575);
	gsl_matrix_set((error_cov_0)[regime], 3, 0, 1.09328138576674);
	gsl_matrix_set((error_cov_0)[regime], 1, 1, -1.2546148516544);
	gsl_matrix_set((error_cov_0)[regime], 2, 1, 0.037475300349649);
	gsl_matrix_set((error_cov_0)[regime], 3, 1, -1.35607107695356);
	gsl_matrix_set((error_cov_0)[regime], 2, 2, -1.57202028392146);
	gsl_matrix_set((error_cov_0)[regime], 3, 2, -0.209314940070664);
	gsl_matrix_set((error_cov_0)[regime], 3, 3, 0.0831122011359859);
	gsl_matrix_set((error_cov_0)[regime], 4, 4, param[30]);
	gsl_matrix_set((error_cov_0)[regime], 5, 4, param[31]);
	gsl_matrix_set((error_cov_0)[regime], 6, 4, param[32]);
	gsl_matrix_set((error_cov_0)[regime], 7, 4, param[33]);
	gsl_matrix_set((error_cov_0)[regime], 4, 5, param[31]);
	gsl_matrix_set((error_cov_0)[regime], 5, 5, param[34]);
	gsl_matrix_set((error_cov_0)[regime], 6, 5, param[35]);
	gsl_matrix_set((error_cov_0)[regime], 7, 5, param[36]);
	gsl_matrix_set((error_cov_0)[regime], 4, 6, param[32]);
	gsl_matrix_set((error_cov_0)[regime], 5, 6, param[35]);
	gsl_matrix_set((error_cov_0)[regime], 6, 6, param[37]);
	gsl_matrix_set((error_cov_0)[regime], 7, 6, param[38]);
	gsl_matrix_set((error_cov_0)[regime], 4, 7, param[33]);
	gsl_matrix_set((error_cov_0)[regime], 5, 7, param[36]);
	gsl_matrix_set((error_cov_0)[regime], 6, 7, param[38]);
	gsl_matrix_set((error_cov_0)[regime], 7, 7, param[39]);
	}
	for(i=0; i < num_sbj; i++){
		mathfunction_softmax(Padd, pr_0[i]);
	}
	gsl_vector_free(Pvector);
	gsl_vector_free(Pintercept);
	gsl_vector_free(Padd);
	gsl_vector_free(Preset);
	gsl_vector_free(eta_local);
}


/**
 * This function modifies some of the parameters so that it satisfies the model constraint.
 * Do not include parameters in noise_cov matrices 
 */
void function_transform(double *param){
}



void function_regime_switch(size_t t, size_t type, double *param, const gsl_vector *co_variate, gsl_matrix *regime_switch_mat){
	gsl_matrix_set_identity(regime_switch_mat);
}

